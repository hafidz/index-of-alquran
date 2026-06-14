import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/database/models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/app_widgets.dart';

class TopikScreen extends ConsumerWidget {
  final int topikId;
  final String namaTopik;
  final int kategoriId;
  final String namaKategori;

  const TopikScreen({
    super.key,
    required this.topikId,
    required this.namaTopik,
    required this.kategoriId,
    required this.namaKategori,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subTopikAsync = ref.watch(subTopikProvider(topikId));
    final ayatAsync     = ref.watch(ayatByTopikProvider(topikId));

    return Scaffold(
      appBar: AppBar(
        title: Text(namaTopik, maxLines: 2, overflow: TextOverflow.ellipsis),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Sub-Topik ─────────────────────────────────────
            subTopikAsync.when(
              data: (list) => list.isEmpty ? const SizedBox.shrink() : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(icon: Icons.account_tree_outlined, title: 'Sub-Topik (${list.length})'),
                  const SizedBox(height: 10),
                  ...list.map((t) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _SubTopikTile(
                      topik: t,
                      onTap: () => context.push('/topik/${t.id}', extra: {
                        'nama': t.nama,
                        'kategori_id': kategoriId,
                        'nama_kategori': namaKategori,
                      }),
                    ),
                  )),
                  const SizedBox(height: 16),
                ],
              ),
              loading: () => LoadingShimmer(count: 3),
              error: (e, _) => ErrorView(message: e.toString()),
            ),

            // ─── Ayat ──────────────────────────────────────────
            ayatAsync.when(
              data: (list) => list.isEmpty ? const SizedBox.shrink() : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionHeader(icon: Icons.auto_stories_outlined, title: 'Ayat Al-Quran (${list.length})'),
                  const SizedBox(height: 10),
                  ...list.map((a) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AyatCard(ayat: a, onTap: () => context.push('/ayat/${a.surat}/${a.ayat}')),
                  )),
                ],
              ),
              loading: () => LoadingShimmer(count: 5),
              error: (e, _) => ErrorView(message: e.toString()),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon; final String title;
  const _SectionHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) => Row(children: [
    Icon(icon, size: 16, color: AppTheme.teal700),
    const SizedBox(width: 7),
    Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.teal700)),
  ]);
}

class _SubTopikTile extends StatelessWidget {
  final Topik topik; final VoidCallback onTap;
  const _SubTopikTile({required this.topik, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppTheme.teal100,
    borderRadius: BorderRadius.circular(AppRadius.sm),
    child: InkWell(
      onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          const Icon(Icons.chevron_right, size: 16, color: AppTheme.teal700),
          const SizedBox(width: 8),
          Expanded(child: Text(topik.nama,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.teal900, fontWeight: FontWeight.w500))),
          if (topik.jumlahAyat > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: AppTheme.teal700, borderRadius: BorderRadius.circular(AppRadius.full)),
              child: Text('${topik.jumlahAyat}', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
        ]),
      ),
    ),
  );
}
