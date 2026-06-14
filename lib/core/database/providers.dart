import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_helper.dart';
import 'models.dart';

// ─── Kategori ─────────────────────────────────────────────────────────────────
final allKategoriProvider = FutureProvider<List<Kategori>>((ref) async {
  final rows = await DatabaseHelper.instance.getAllKategori();
  return rows.map((r) => Kategori.fromMap(r)).toList();
});

// ─── Topik ────────────────────────────────────────────────────────────────────
final topikByKategoriProvider = FutureProvider.family<List<Topik>, int>((ref, katId) async {
  final rows = await DatabaseHelper.instance.getTopikByKategori(katId);
  return rows.map((r) => Topik.fromMap({...r, 'kategori_id': katId})).toList();
});

final subTopikProvider = FutureProvider.family<List<Topik>, int>((ref, parentId) async {
  final rows = await DatabaseHelper.instance.getSubTopik(parentId);
  return rows.map((r) => Topik.fromMap(r)).toList();
});

// ─── Ayat ─────────────────────────────────────────────────────────────────────
final ayatByTopikProvider = FutureProvider.family<List<AyatModel>, int>((ref, topikId) async {
  final rows = await DatabaseHelper.instance.getAyatByTopik(topikId);
  final futures = rows.map((r) async {
    final bm = await DatabaseHelper.instance.isBookmarked(r['surat'] as int, r['ayat'] as int);
    return AyatModel.fromMap(r, bookmarked: bm);
  });
  return Future.wait(futures);
});

final ayatDetailProvider = FutureProvider.family<AyatModel?, ({int surat, int ayat})>((ref, p) async {
  final row = await DatabaseHelper.instance.getAyatDetail(p.surat, p.ayat);
  if (row == null) return null;
  final bm = await DatabaseHelper.instance.isBookmarked(p.surat, p.ayat);
  return AyatModel.fromMap(row, bookmarked: bm);
});

// ─── Bookmark ─────────────────────────────────────────────────────────────────
final bookmarkListProvider = FutureProvider<List<BookmarkModel>>((ref) async {
  final rows = await DatabaseHelper.instance.getAllBookmarks();
  return rows.map((r) => BookmarkModel.fromMap(r)).toList();
});

class BookmarkNotifier extends StateNotifier<AsyncValue<List<BookmarkModel>>> {
  BookmarkNotifier() : super(const AsyncValue.loading()) {
    _load();
  }

  Future<void> _load() async {
    state = const AsyncValue.loading();
    try {
      final rows = await DatabaseHelper.instance.getAllBookmarks();
      state = AsyncValue.data(rows.map((r) => BookmarkModel.fromMap(r)).toList());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<bool> toggle(int surat, int ayat) async {
    final isNow = await DatabaseHelper.instance.toggleBookmark(surat, ayat);
    await _load();
    return isNow;
  }

  Future<void> remove(int surat, int ayat) async {
    await DatabaseHelper.instance.removeBookmark(surat, ayat);
    await _load();
  }

  Future<void> refresh() => _load();
}

final bookmarkNotifierProvider =
    StateNotifierProvider<BookmarkNotifier, AsyncValue<List<BookmarkModel>>>(
  (ref) => BookmarkNotifier(),
);

// ─── Ayat of the Day ──────────────────────────────────────────────────────────
final ayatOfTheDayProvider = FutureProvider<AyatModel?>((ref) async {
  final prefs = await SharedPreferences.getInstance();
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final savedDate = prefs.getString('aotd_date');

  if (savedDate == today) {
    final surat = prefs.getInt('aotd_surat');
    final ayat  = prefs.getInt('aotd_ayat');
    if (surat != null && ayat != null) {
      final row = await DatabaseHelper.instance.getAyatDetail(surat, ayat);
      if (row != null) return AyatModel.fromMap(row);
    }
  }

  // Generate baru untuk hari ini
  final row = await DatabaseHelper.instance.getRandomAyat();
  if (row == null) return null;

  await prefs.setString('aotd_date', today);
  await prefs.setInt('aotd_surat', row['surat'] as int);
  await prefs.setInt('aotd_ayat', row['ayat'] as int);

  return AyatModel.fromMap(row);
});

// ─── Stats ────────────────────────────────────────────────────────────────────
final dbStatsProvider = FutureProvider<Map<String, int>>((ref) async {
  return DatabaseHelper.instance.getStats();
});

// ─── Search ───────────────────────────────────────────────────────────────────
class SearchNotifier extends StateNotifier<AsyncValue<List<SearchResult>>> {
  SearchNotifier() : super(const AsyncValue.data([]));

  Future<void> search(String query) async {
    if (query.trim().length < 2) { state = const AsyncValue.data([]); return; }
    state = const AsyncValue.loading();
    try {
      final topikRows = await DatabaseHelper.instance.searchTopik(query);
      final ayatRows  = await DatabaseHelper.instance.searchAyat(query);
      final results = <SearchResult>[];
      for (final r in topikRows) {
        results.add(SearchResult(
          type: SearchResultType.topik, id: r['id'] as int,
          judul: r['nama'] as String, subtitle: r['nama_kategori'] as String?,
          kategoriId: r['kategori_id'] as int?,
        ));
      }
      for (final r in ayatRows) {
        final s = r['surat'] as int; final a = r['ayat'] as int;
        results.add(SearchResult(
          type: SearchResultType.ayat, id: s * 1000 + a,
          judul: 'QS. $s:$a', subtitle: r['teks'] as String?,
          surat: s, ayatNum: a,
        ));
      }
      state = AsyncValue.data(results);
    } catch (e, st) { state = AsyncValue.error(e, st); }
  }

  void clear() => state = const AsyncValue.data([]);
}

final searchNotifierProvider =
    StateNotifierProvider<SearchNotifier, AsyncValue<List<SearchResult>>>(
  (ref) => SearchNotifier(),
);
