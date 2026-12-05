import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:puppet/common/layout/adaptive_shell.dart';
import 'package:puppet/common/widgets/app_scaffold.dart';
import 'package:puppet/features/module/presentation/view/favorites_screen.dart';
import 'package:puppet/features/module/presentation/view/module_detail_screen.dart';
import 'package:puppet/features/module/presentation/view/module_list_screen.dart';
import 'package:puppet/l10n/app_localizations.dart';

abstract final class AppRoutes {
  static const String list = '/';
  static const String favorites = '/favorites';

  static String detail(String slug, {bool fromFavorites = false}) {
    final parent = fromFavorites ? favorites : '';
    return '$parent/module/${Uri.encodeComponent(slug)}';
  }

  static void open(BuildContext context, String location) {
    if (AdaptiveShell.isExpanded(context)) {
      context.go(location);
    } else {
      context.push(location);
    }
  }
}

abstract final class AppRouter {
  static final GoRouter router = _create();

  static GoRouter _create() {
    GoRouter.optionURLReflectsImperativeAPIs = true;
    return GoRouter(
      initialLocation: AppRoutes.list,
      routes: [
        ShellRoute(
          builder: (_, _, child) => AdaptiveShell(child: child),
          routes: [
            GoRoute(
              path: AppRoutes.list,
              pageBuilder: (context, state) =>
                  _page(context, state, const _HomeScreen()),
              routes: [
                _detailRoute(),
                GoRoute(
                  path: 'favorites',
                  pageBuilder: (context, state) =>
                      _page(context, state, const FavoritesScreen()),
                  routes: [_detailRoute(fromFavorites: true)],
                ),
              ],
            ),
          ],
        ),
      ],
      errorBuilder: (context, state) => AppScaffold(
        body: Center(child: Text(AppLocalizations.of(context).pageNotFound)),
      ),
    );
  }

  static GoRoute _detailRoute({bool fromFavorites = false}) => GoRoute(
    path: 'module/:slug',
    pageBuilder: (context, state) {
      final slug = state.pathParameters['slug']!;
      return _page(
        context,
        state,
        ModuleDetailScreen(
          key: ValueKey(slug),
          slug: slug,
          fromFavorites: fromFavorites,
        ),
      );
    },
  );

  static Page<void> _page(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    final expanded = AdaptiveShell.isExpanded(context);
    final duration = expanded
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (expanded) return child;
        return SlideTransition(
          position: Tween(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
    );
  }
}

class _HomeScreen extends StatelessWidget {
  const _HomeScreen();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      body: AdaptiveShell.isExpanded(context)
          ? Center(child: Text(AppLocalizations.of(context).selectModule))
          : const ModuleListScreen(),
    );
  }
}
