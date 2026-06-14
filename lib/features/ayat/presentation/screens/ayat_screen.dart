import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/database/models.dart';
import '../../../../core/theme/app_theme.dart';

class AyatScreen extends ConsumerWidget {
  final int surat;
  final int ayat;
  const AyatScreen({super.key, required this.surat, required this.ayat});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ayatAsync = ref.watch(ayatDetailProvider((surat: surat, ayat: ayat)));

    return Scaffold(
      appBar: AppBar(
        title: Text('QS. $surat:$ayat'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new, size: 18), onPressed: () => context.pop()),
        actions: [
          ayatAsync.whenData((a) => a != null ? Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              icon: Icon(a.isBookmarked ? Icons.bookmark : Icons.bookmark_outline, color: a.isBookmarked ? AppTheme.gold500 : Colors.white),
              onPressed: () async {
                final isNow = await ref.read(bookmarkNotifierProvider.notifier).toggle(surat, ayat);
                ref.invalidate(ayatDetailProvider((surat: surat, ayat: ayat)));
                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(isNow ? '✨ Ditambahkan ke bookmark' : 'Bookmark dihapus'),
                  behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2),
                ));
              },
            ),
            IconButton(
              icon: const Icon(Icons.share_outlined, color: Colors.white),
              onPressed: () => Share.share(a.shareText, subject: a.namaLengkap),
            ),
          ]) : const SizedBox.shrink()).value ?? const SizedBox.shrink(),
        ],
      ),
      body: ayatAsync.when(
        data: (a) => a == null
            ? const Center(child: Text('Ayat tidak ditemukan'))
            : _AyatBody(ayat: a),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.teal700)),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class _AyatBody extends StatelessWidget {
  final AyatModel ayat;
  const _AyatBody({required this.ayat});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      child: Column(children: [
        // Header
        Column(children: [
          if (ayat.namaSurat != null)
            Text(ayat.namaSurat!, textDirection: TextDirection.rtl,
              style: const TextStyle(fontFamily: 'Amiri', fontSize: 24, color: AppTheme.teal700, fontWeight: FontWeight.bold)),
          if (ayat.namaSuratLatin != null)
            Padding(padding: const EdgeInsets.only(top: 3, bottom: 10),
              child: Text(ayat.namaSuratLatin!, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.inkLight, letterSpacing: 0.5))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
            decoration: BoxDecoration(color: AppTheme.teal700, borderRadius: BorderRadius.circular(AppRadius.full)),
            child: Text('QS. ${ayat.surat} : ${ayat.ayat}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14, letterSpacing: 0.5)),
          ),
        ]),
        const SizedBox(height: 24),

        // Teks Arab
        if (ayat.teksArab != null) ...[
          _DetailCard(
            accentColor: AppTheme.gold500, label: 'Teks Arab',
            child: Align(alignment: Alignment.centerRight,
              child: Text(ayat.teksArab!, textAlign: TextAlign.right, textDirection: TextDirection.rtl,
                style: const TextStyle(fontFamily: 'Amiri', fontSize: 26, height: 2.0, color: AppTheme.ink))),
          ),
          const SizedBox(height: 12),
        ],

        // Terjemahan
        if (ayat.teks != null) ...[
          _DetailCard(
            accentColor: AppTheme.teal500, label: 'Terjemahan',
            child: Text(ayat.teks!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.85, fontStyle: FontStyle.italic)),
          ),
          const SizedBox(height: 20),
        ],

        // Ornamen
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 36, height: 0.5, color: AppTheme.gold500),
          const SizedBox(width: 7),
          Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppTheme.gold500, shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Container(width: 9, height: 9, decoration: BoxDecoration(border: Border.all(color: AppTheme.gold500, width: 1.5), shape: BoxShape.circle)),
          const SizedBox(width: 4),
          Container(width: 5, height: 5, decoration: const BoxDecoration(color: AppTheme.gold500, shape: BoxShape.circle)),
          const SizedBox(width: 7),
          Container(width: 36, height: 0.5, color: AppTheme.gold500),
        ]),
        const SizedBox(height: 20),

        // Copy button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: '${ayat.teksArab ?? ''}\n\n"${ayat.teks ?? ''}"\n\n— ${ayat.namaLengkap}'));
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                content: Text('Ayat disalin'), behavior: SnackBarBehavior.floating, duration: Duration(seconds: 2),
              ));
            },
            icon: const Icon(Icons.copy_outlined, size: 16),
            label: const Text('Salin Ayat'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.teal700,
              side: const BorderSide(color: AppTheme.teal100),
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.sm)),
            ),
          ),
        ),
      ]),
    );
  }
}

class _DetailCard extends StatelessWidget {
  final Color accentColor; final String label; final Widget child;
  const _DetailCard({required this.accentColor, required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(AppRadius.md), border: Border.all(color: AppTheme.teal100)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(width: 3, height: 13, decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 7),
        Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.inkLight, letterSpacing: 0.6, fontWeight: FontWeight.w600)),
      ]),
      const SizedBox(height: 12),
      const Divider(color: AppTheme.teal100, height: 1),
      const SizedBox(height: 14),
      child,
    ]),
  );
}
