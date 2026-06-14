import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../core/theme/app_theme.dart';
import '../../core/database/models.dart';
import '../../core/database/providers.dart';

// ─── AyatCard ─────────────────────────────────────────────────────────────────
class AyatCard extends ConsumerWidget {
  final AyatModel ayat;
  final VoidCallback onTap;
  const AyatCard({super.key, required this.ayat, required this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppTheme.teal100)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: AppTheme.teal700, borderRadius: BorderRadius.circular(AppRadius.full)),
                child: Text(ayat.referensi, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              if (ayat.namaSuratLatin != null) ...[
                const SizedBox(width: 6),
                Text(ayat.namaSuratLatin!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.teal700, fontStyle: FontStyle.italic)),
              ],
              const Spacer(),
              // Bookmark btn
              GestureDetector(
                onTap: () async {
                  final isNow = await ref.read(bookmarkNotifierProvider.notifier).toggle(ayat.surat, ayat.ayat);
                  if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(isNow ? '✨ Ditambahkan ke bookmark' : 'Bookmark dihapus'),
                    behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2),
                  ));
                },
                child: Icon(
                  ayat.isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                  size: 18, color: ayat.isBookmarked ? AppTheme.gold500 : AppTheme.inkLight,
                ),
              ),
            ]),
            if (ayat.teksArab != null) ...[
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerRight,
                child: Text(ayat.teksArab!, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                  style: const TextStyle(fontFamily: 'Amiri', fontSize: 18, height: 1.8, color: AppTheme.ink))),
              const Divider(color: AppTheme.teal100, height: 14),
            ],
            if (ayat.teks != null)
              Text(ayat.teks!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6, color: AppTheme.inkLight, fontStyle: FontStyle.italic),
                maxLines: 3, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}

// ─── Loading Shimmer ──────────────────────────────────────────────────────────
class LoadingShimmer extends StatelessWidget {
  final int count; final bool isGrid;
  const LoadingShimmer({super.key, this.count = 6, this.isGrid = false});

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
    baseColor: Colors.grey.shade200, highlightColor: Colors.grey.shade100,
    child: isGrid
        ? GridView.builder(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.1),
            itemCount: count,
            itemBuilder: (_, __) => Container(decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md))),
          )
        : ListView.separated(
            shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16), itemCount: count,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, __) => Container(height: 68, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md))),
          ),
  );
}

// ─── Error View ───────────────────────────────────────────────────────────────
class ErrorView extends StatelessWidget {
  final String message; final VoidCallback? onRetry;
  const ErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.error_outline, size: 48, color: AppTheme.inkLight),
        const SizedBox(height: 12),
        Text('Terjadi kesalahan', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 6),
        Text(message, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
        if (onRetry != null) ...[
          const SizedBox(height: 16),
          TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh, size: 16), label: const Text('Coba lagi'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.teal700)),
        ],
      ]),
    ),
  );
}
