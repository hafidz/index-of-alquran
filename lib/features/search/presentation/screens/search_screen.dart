import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/database/providers.dart';
import '../../../../core/database/models.dart';
import '../../../../core/theme/app_theme.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      ref.read(searchNotifierProvider.notifier).search(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final searchState = ref.watch(searchNotifierProvider);

    return Scaffold(
      backgroundColor: AppTheme.cream,
      appBar: AppBar(
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => context.pop(),
        ),
        title: TextField(
          controller: _controller,
          autofocus: true,
          onChanged: _onSearch,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Cari topik atau teks ayat...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: ValueListenableBuilder(
              valueListenable: _controller,
              builder: (_, val, __) => val.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _controller.clear();
                        ref.read(searchNotifierProvider.notifier).clear();
                      },
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      body: searchState.when(
        data: (results) {
          if (_controller.text.isEmpty) {
            return _buildEmptyState(context);
          }
          if (results.isEmpty) {
            return _buildNoResult(context);
          }

          // Pisahkan topik dan ayat
          final topikResults = results
              .where((r) => r.type == SearchResultType.topik)
              .toList();
          final ayatResults = results
              .where((r) => r.type == SearchResultType.ayat)
              .toList();

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (topikResults.isNotEmpty) ...[
                _ResultHeader(
                  icon: Icons.list_alt_outlined,
                  title: 'Topik (${topikResults.length})',
                ),
                const SizedBox(height: 8),
                ...topikResults.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _TopikResultTile(
                    result: r,
                    query: _controller.text,
                    onTap: () => context.push(
                      '/topik/${r.id}',
                      extra: {
                        'nama': r.judul,
                        'kategori_id': r.kategoriId ?? 0,
                      },
                    ),
                  ),
                )),
                const SizedBox(height: 16),
              ],
              if (ayatResults.isNotEmpty) ...[
                _ResultHeader(
                  icon: Icons.auto_stories_outlined,
                  title: 'Ayat (${ayatResults.length})',
                ),
                const SizedBox(height: 8),
                ...ayatResults.map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _AyatResultTile(
                    result: r,
                    query: _controller.text,
                    onTap: () => context.push(
                      '/ayat/${r.surat}/${r.ayatNum}',
                    ),
                  ),
                )),
              ],
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppTheme.teal700),
        ),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search, size: 64, color: AppTheme.teal100),
          const SizedBox(height: 16),
          Text(
            'Ketik untuk mencari',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.inkLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cari berdasarkan topik (ex: shalat, tauhid)\natau teks ayat (ex: syukur, sabar)',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResult(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 64, color: AppTheme.teal100),
          const SizedBox(height: 16),
          Text(
            'Tidak ditemukan',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: AppTheme.inkLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Coba kata kunci lain',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _ResultHeader extends StatelessWidget {
  final IconData icon;
  final String title;

  const _ResultHeader({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppTheme.teal700),
        const SizedBox(width: 6),
        Text(
          title,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: AppTheme.teal700,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TopikResultTile extends StatelessWidget {
  final SearchResult result;
  final String query;
  final VoidCallback onTap;

  const _TopikResultTile({
    required this.result,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.teal100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.list_alt_outlined,
                  size: 18,
                  color: AppTheme.teal700,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      result.judul,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (result.subtitle != null)
                      Text(
                        result.subtitle!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.teal700,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppTheme.inkLight, size: 18),
            ],
          ),
        ),
      ),
    );
  }
}

class _AyatResultTile extends StatelessWidget {
  final SearchResult result;
  final String query;
  final VoidCallback onTap;

  const _AyatResultTile({
    required this.result,
    required this.query,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.teal700,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  result.judul,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  result.subtitle ?? '',
                  style: Theme.of(context).textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
