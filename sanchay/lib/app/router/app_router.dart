
import 'package:go_router/go_router.dart';
import 'package:sanchay/app/app-home/app_home.dart';


import 'route_names.dart';
import 'route_paths.dart';

class AppRouter {
  AppRouter._();

  static final GoRouter router = GoRouter(
    initialLocation: RoutePaths.home,
    routes: [
      GoRoute(
        path: RoutePaths.home,
        name: RouteNames.home,
        builder: (context, state) => const AppHome(),
      ),
    ],
  );
}
