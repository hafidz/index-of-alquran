import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/database/models.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_shimmer.dart';

class KategoriScreen extends ConsumerWidget {
  final int kategoriId;
  final String namaKategori;

  const KategoriScreen({
    super.key,
    required this.kategoriId,
    required this.namaKategori,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topikAsync = ref.watch(topikByKategoriProvider(kategoriId));

    return Scaffold(
      appBar: AppBar(
        title: Text(namaKategori),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
      ),
      body: topikAsync.when(
        data: (list) => list.isEmpty
            ? const Center(child: Text('Tidak ada topik'))
            : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) => _TopikTile(
                  topik: list[index],
                  onTap: () => context.push(
                    '/topik/${list[index].id}',
                    extra: {
                      'nama': list[index].nama,
                      'kategori_id': kategoriId,
                    },
                  ),
                ),
              ),
        loading: () => LoadingShimmer(count: 10),
        error: (e, _) => ErrorView(message: e.toString()),
      ),
    );
  }
}

class _TopikTile extends StatelessWidget {
  final Topik topik;
  final VoidCallback onTap;

  const _TopikTile({required this.topik, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppTheme.teal100),
          ),
          child: Row(
            children: [
              // Left accent bar
              Container(
                width: 3,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.teal500,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      topik.nama,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    if (topik.hasSub || topik.hasAyat) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          if (topik.hasSub) ...[
                            Icon(
                              Icons.subdirectory_arrow_right,
                              size: 13,
                              color: AppTheme.teal700,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${topik.jumlahSub} sub-topik',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppTheme.teal700,
                              ),
                            ),
                          ],
                          if (topik.hasSub && topik.hasAyat)
                            const Text('  ·  ',
                                style: TextStyle(color: AppTheme.inkLight, fontSize: 12)),
                          if (topik.hasAyat) ...[
                            Icon(
                              Icons.auto_stories_outlined,
                              size: 13,
                              color: AppTheme.inkLight,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${topik.jumlahAyat} ayat',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right,
                color: AppTheme.inkLight,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
