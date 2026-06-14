import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/kategori/presentation/screens/kategori_screen.dart';
import '../../features/topik/presentation/screens/topik_screen.dart';
import '../../features/ayat/presentation/screens/ayat_screen.dart';
import '../../features/search/presentation/screens/search_screen.dart';
import '../../features/bookmark/presentation/screens/bookmark_screen.dart';

class AppRoutes {
  static const home     = '/';
  static const kategori = '/kategori/:id';
  static const topik    = '/topik/:id';
  static const ayat     = '/ayat/:surat/:ayat';
  static const search   = '/search';
  static const bookmark = '/bookmark';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      ShellRoute(
        builder: (context, state, child) => _AppShell(child: child),
        routes: [
          GoRoute(path: AppRoutes.home,     builder: (c, s) => const HomeScreen()),
          GoRoute(path: AppRoutes.search,   builder: (c, s) => const SearchScreen()),
          GoRoute(path: AppRoutes.bookmark, builder: (c, s) => const BookmarkScreen()),
        ],
      ),
      GoRoute(
        path: AppRoutes.kategori,
        pageBuilder: (c, s) => _slide(s, KategoriScreen(
          kategoriId: int.parse(s.pathParameters['id']!),
          namaKategori: s.extra as String? ?? '',
        )),
      ),
      GoRoute(
        path: AppRoutes.topik,
        pageBuilder: (c, s) {
          final e = s.extra as Map<String, dynamic>? ?? {};
          return _slide(s, TopikScreen(
            topikId: int.parse(s.pathParameters['id']!),
            namaTopik: e['nama'] ?? '',
            kategoriId: e['kategori_id'] ?? 0,
            namaKategori: e['nama_kategori'] ?? '',
          ));
        },
      ),
      GoRoute(
        path: AppRoutes.ayat,
        pageBuilder: (c, s) => _slide(s, AyatScreen(
          surat: int.parse(s.pathParameters['surat']!),
          ayat: int.parse(s.pathParameters['ayat']!),
        )),
      ),
    ],
  );
});

CustomTransitionPage _slide(GoRouterState s, Widget child) {
  return CustomTransitionPage(
    key: s.pageKey, child: child,
    transitionsBuilder: (c, a, sa, child) => SlideTransition(
      position: a.drive(Tween(begin: const Offset(1,0), end: Offset.zero)
          .chain(CurveTween(curve: Curves.easeInOutCubic))),
      child: child,
    ),
  );
}

// ─── Shell dengan Bottom Nav ──────────────────────────────────────────────────
class _AppShell extends ConsumerWidget {
  final Widget child;
  const _AppShell({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).uri.toString();

    int currentIndex = 0;
    if (location == '/search')   currentIndex = 1;
    if (location == '/bookmark') currentIndex = 2;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFD0EDEB),
        onDestinationSelected: (i) {
          if (i == 0) context.go('/');
          if (i == 1) context.go('/search');
          if (i == 2) context.go('/bookmark');
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.search_outlined), selectedIcon: Icon(Icons.search), label: 'Cari'),
          NavigationDestination(icon: Icon(Icons.bookmark_outline), selectedIcon: Icon(Icons.bookmark), label: 'Bookmark'),
        ],
      ),
    );
  }
}
