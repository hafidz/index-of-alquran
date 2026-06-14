import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/database/models.dart';
import '../../../../core/database/providers.dart';
import '../../../../core/theme/app_theme.dart';

class BookmarkScreen extends ConsumerWidget {
  const BookmarkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bmState = ref.watch(bookmarkNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bookmark'),
        actions: [
          bmState.whenData((list) => list.isNotEmpty
            ? TextButton(
                onPressed: () => _confirmClearAll(context, ref),
                child: const Text('Hapus Semua', style: TextStyle(color: Colors.white70, fontSize: 12)),
              )
            : const SizedBox.shrink()
          ).value ?? const SizedBox.shrink(),
        ],
      ),
      body: bmState.when(
        data: (list) => list.isEmpty ? _buildEmpty(context) : _buildList(context, ref, list),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.teal700)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.bookmark_outline, size: 64, color: AppTheme.teal100),
          const SizedBox(height: 16),
          Text('Belum ada bookmark', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTheme.inkLight)),
          const SizedBox(height: 8),
          Text(
            'Tap ikon bookmark pada ayat\nuntuk menyimpannya di sini',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: () => context.go('/'),
            icon: const Icon(Icons.explore_outlined, size: 16),
            label: const Text('Jelajahi Ayat'),
            style: TextButton.styleFrom(foregroundColor: AppTheme.teal700),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, WidgetRef ref, List<BookmarkModel> list) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, i) => _BookmarkCard(
        bm: list[i],
        onTap: () => context.push('/ayat/${list[i].surat}/${list[i].ayat}'),
        onDelete: () => ref.read(bookmarkNotifierProvider.notifier).remove(list[i].surat, list[i].ayat),
        onShare: () => _shareAyat(list[i]),
      ),
    );
  }

  void _shareAyat(BookmarkModel bm) {
    final text = '${bm.teksArab ?? ''}\n\n"${bm.teks ?? ''}"\n\n— QS. ${bm.namaSuratLatin ?? bm.surat} (${bm.surat}:${bm.ayat})\n\n#IndexAlQuran';
    Share.share(text, subject: 'QS. ${bm.surat}:${bm.ayat}');
  }

  void _confirmClearAll(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Semua?'),
        content: const Text('Semua bookmark akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final list = ref.read(bookmarkNotifierProvider).value ?? [];
              for (final b in list) {
                await ref.read(bookmarkNotifierProvider.notifier).remove(b.surat, b.ayat);
              }
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  final BookmarkModel bm;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onShare;

  const _BookmarkCard({required this.bm, required this.onTap, required this.onDelete, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppTheme.teal100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: AppTheme.teal700, borderRadius: BorderRadius.circular(20)),
                    child: Text(bm.referensi, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                  if (bm.namaSuratLatin != null) ...[
                    const SizedBox(width: 7),
                    Text(bm.namaSuratLatin!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.teal700, fontStyle: FontStyle.italic)),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.share_outlined, size: 18, color: AppTheme.inkLight),
                    onPressed: onShare, padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.inkLight),
                    onPressed: onDelete, padding: EdgeInsets.zero, constraints: const BoxConstraints(),
                  ),
                ],
              ),
              if (bm.teksArab != null) ...[
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(bm.teksArab!, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                    style: const TextStyle(fontFamily: 'Amiri', fontSize: 18, height: 1.8, color: AppTheme.ink)),
                ),
                const Divider(color: AppTheme.teal100, height: 14),
              ],
              if (bm.teks != null)
                Text(bm.teks!, style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.6, color: AppTheme.inkLight, fontStyle: FontStyle.italic), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
