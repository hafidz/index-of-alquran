import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/database/models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/router/app_router.dart';
import '../../../../shared/widgets/app_widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kategoriAsync = ref.watch(allKategoriProvider);
    final statsAsync    = ref.watch(dbStatsProvider);
    final aotdAsync     = ref.watch(ayatOfTheDayProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // ─── App Bar ──────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 160,
            floating: false, pinned: true,
            backgroundColor: AppTheme.teal700,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Text('Index Al-Quran',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
              background: _buildHeroBg(context, statsAsync),
            ),
            actions: [
              IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () => context.go(AppRoutes.search)),
            ],
          ),

          // ─── Ayat of the Day ──────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: aotdAsync.when(
                data: (a) => a != null ? _AotdCard(ayat: a) : const SizedBox.shrink(),
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
              ),
            ),
          ),

          // ─── Section Title ────────────────────────────────────
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
            sliver: SliverToBoxAdapter(
              child: Text('Klasifikasi Ayat', style: Theme.of(context).textTheme.titleMedium),
            ),
          ),

          // ─── Grid Kategori ────────────────────────────────────
          kategoriAsync.when(
            data: (list) => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.1,
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _KategoriCard(
                    kategori: list[i],
                    onTap: () => context.push('/kategori/${list[i].id}', extra: list[i].nama),
                  ),
                  childCount: list.length,
                ),
              ),
            ),
            loading: () => SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverToBoxAdapter(child: LoadingShimmer(count: 8, isGrid: true)),
            ),
            error: (e, _) => SliverToBoxAdapter(child: ErrorView(message: e.toString())),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
        ],
      ),
    );
  }

  Widget _buildHeroBg(BuildContext context, AsyncValue<Map<String, int>> statsAsync) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppTheme.teal900, AppTheme.teal700], begin: Alignment.topLeft, end: Alignment.bottomRight),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 60, 16, 50),
        child: Align(
          alignment: Alignment.bottomLeft,
          child: statsAsync.whenData((s) => Wrap(
            spacing: 6, runSpacing: 6,
            children: [
              _StatChip('${s['kategori']} Kategori', Icons.category_outlined),
              _StatChip('${s['topik']} Topik', Icons.list_alt_outlined),
              _StatChip('${s['ayat']} Ayat', Icons.auto_stories_outlined),
              if ((s['bookmark'] ?? 0) > 0)
                _StatChip('${s['bookmark']} Bookmark', Icons.bookmark_outline),
            ],
          )).value ?? const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label; final IconData icon;
  const _StatChip(this.label, this.icon);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: AppTheme.gold300, size: 12),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w500)),
    ]),
  );
}

// ─── Ayat of the Day Card ────────────────────────────────────────────────────
class _AotdCard extends ConsumerWidget {
  final AyatModel ayat;
  const _AotdCard({required this.ayat});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppTheme.teal900, AppTheme.teal700], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.auto_awesome, color: AppTheme.gold300, size: 13),
            const SizedBox(width: 5),
            Text('Ayat Hari Ini', style: TextStyle(color: AppTheme.gold300, fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8)),
          ]),
          const SizedBox(height: 10),
          if (ayat.teksArab != null)
            Align(
              alignment: Alignment.centerRight,
              child: Text(ayat.teksArab!, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 20, height: 1.8, color: Colors.white)),
            ),
          const SizedBox(height: 8),
          if (ayat.teks != null)
            Text('"${ayat.teks!}"',
              style: const TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic, height: 1.6),
              maxLines: 3, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 12),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
              child: Text('${ayat.referensi} · ${ayat.namaSuratLatin ?? ''}',
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
            ),
            const Spacer(),
            _AotdBtn(icon: Icons.bookmark_outline, label: 'Simpan',
              onTap: () async {
                final isNow = await ref.read(bookmarkNotifierProvider.notifier).toggle(ayat.surat, ayat.ayat);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(isNow ? '✨ Ditambahkan ke bookmark' : 'Bookmark dihapus'),
                    behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2),
                  ));
                }
              },
            ),
            const SizedBox(width: 6),
            _AotdBtn(icon: Icons.arrow_forward, label: 'Lihat',
              onTap: () => context.push('/ayat/${ayat.surat}/${ayat.ayat}'),
              filled: true,
            ),
          ]),
        ],
      ),
    );
  }
}

class _AotdBtn extends StatelessWidget {
  final IconData icon; final String label;
  final VoidCallback onTap; final bool filled;
  const _AotdBtn({required this.icon, required this.label, required this.onTap, this.filled = false});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: filled ? AppTheme.gold500 : Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: 12, color: Colors.white),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w600)),
      ]),
    ),
  );
}

// ─── Kategori Card ────────────────────────────────────────────────────────────
class _KategoriCard extends StatelessWidget {
  final Kategori kategori; final VoidCallback onTap;
  const _KategoriCard({required this.kategori, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppTheme.teal100)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(color: AppTheme.teal100, borderRadius: BorderRadius.circular(AppRadius.sm)),
            child: Center(child: Text(kategori.iconEmoji, style: const TextStyle(fontSize: 21))),
          ),
          const Spacer(),
          Text(kategori.nama, style: Theme.of(context).textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text('${kategori.jumlahTopik} topik',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.teal700, fontWeight: FontWeight.w500)),
        ]),
      ),
    ),
  );
}
