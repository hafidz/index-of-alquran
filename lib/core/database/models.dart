// ─── Kategori ────────────────────────────────────────────────────────────────
class Kategori {
  final int id;
  final String nama;
  final int jumlahTopik;
  const Kategori({required this.id, required this.nama, required this.jumlahTopik});
  factory Kategori.fromMap(Map<String, dynamic> m) => Kategori(
    id: m['id'] as int, nama: m['nama'] as String,
    jumlahTopik: m['jumlah_topik'] as int? ?? 0,
  );
  String get iconEmoji {
    const icons = {
      'IMAN':'🌟','ILMU':'📚','BANGSA-BANGSA TERDAHULU':'🏛️','SEJARAH':'📜',
      "AL QUR'AN":'📖','AKHLAQ & ADAB':'🤲','IBADAH':'🕌',
      'MAKANAN & MINUMAN':'🍽️','PAKAIAN & PERHIASAN':'👘','HUKUM PRIVAT':'⚖️',
      'MUAMALAT':'🤝','PERADILAN & HAKIM':'🏛','HUKUM PIDANA, JINAYAH':'📋','JIHAD':'🛡️',
    };
    return icons[nama] ?? '📌';
  }
}

// ─── Topik ───────────────────────────────────────────────────────────────────
class Topik {
  final int id;
  final int kategoriId;
  final int? parentId;
  final String nama;
  final int level;
  final int jumlahAyat;
  final int jumlahSub;
  const Topik({
    required this.id, required this.kategoriId, this.parentId,
    required this.nama, required this.level,
    this.jumlahAyat = 0, this.jumlahSub = 0,
  });
  factory Topik.fromMap(Map<String, dynamic> m) => Topik(
    id: m['id'] as int, kategoriId: m['kategori_id'] as int? ?? 0,
    parentId: m['parent_id'] as int?, nama: m['nama'] as String,
    level: m['level'] as int? ?? 0,
    jumlahAyat: m['jumlah_ayat'] as int? ?? 0,
    jumlahSub: m['jumlah_sub'] as int? ?? 0,
  );
  bool get hasSub => jumlahSub > 0;
  bool get hasAyat => jumlahAyat > 0;
}

// ─── Ayat ────────────────────────────────────────────────────────────────────
class AyatModel {
  final int surat;
  final int ayat;
  final String? teks;
  final String? teksArab;
  final String? namaSurat;
  final String? namaSuratLatin;
  final bool isBookmarked;

  const AyatModel({
    required this.surat, required this.ayat,
    this.teks, this.teksArab, this.namaSurat, this.namaSuratLatin,
    this.isBookmarked = false,
  });

  factory AyatModel.fromMap(Map<String, dynamic> m, {bool bookmarked = false}) => AyatModel(
    surat: m['surat'] as int, ayat: m['ayat'] as int,
    teks: m['teks'] as String?, teksArab: m['teks_arab'] as String?,
    namaSurat: m['nama_surat'] as String?,
    namaSuratLatin: m['nama_surat_latin'] as String?,
    isBookmarked: bookmarked,
  );

  String get referensi => 'QS. $surat:$ayat';
  String get namaLengkap => namaSuratLatin != null ? 'QS. $namaSuratLatin ($surat:$ayat)' : referensi;

  String get shareText =>
    '${teksArab ?? ''}\n\n"${teks ?? ''}"\n\n— $namaLengkap\n\n#IndexAlQuran';
}

// ─── Bookmark ────────────────────────────────────────────────────────────────
class BookmarkModel {
  final int surat;
  final int ayat;
  final DateTime savedAt;
  final String? teks;
  final String? teksArab;
  final String? namaSurat;
  final String? namaSuratLatin;

  const BookmarkModel({
    required this.surat, required this.ayat, required this.savedAt,
    this.teks, this.teksArab, this.namaSurat, this.namaSuratLatin,
  });

  factory BookmarkModel.fromMap(Map<String, dynamic> m) => BookmarkModel(
    surat: m['surat'] as int, ayat: m['ayat'] as int,
    savedAt: DateTime.fromMillisecondsSinceEpoch(m['saved_at'] as int),
    teks: m['teks'] as String?, teksArab: m['teks_arab'] as String?,
    namaSurat: m['nama_surat'] as String?,
    namaSuratLatin: m['nama_surat_latin'] as String?,
  );

  String get referensi => 'QS. $surat:$ayat';
}

// ─── Search Result ───────────────────────────────────────────────────────────
class SearchResult {
  final SearchResultType type;
  final int id;
  final String judul;
  final String? subtitle;
  final int? surat;
  final int? ayatNum;
  final int? kategoriId;
  const SearchResult({
    required this.type, required this.id, required this.judul,
    this.subtitle, this.surat, this.ayatNum, this.kategoriId,
  });
}
enum SearchResultType { topik, ayat }
