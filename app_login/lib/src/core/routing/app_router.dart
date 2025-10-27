import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:app_login/src/features/auth/presentation/login/screens/login_screen.dart';
import 'package:app_login/src/features/auth/presentation/password_recovery/screens/change_password_screen.dart';
import 'package:app_login/src/features/auth/presentation/password_recovery/screens/password_recovery_screen.dart';
import 'package:app_login/src/features/home/presentation/screens/home_screen.dart';
import 'package:app_login/src/features/auth/application/auth_cubit.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _subscription;
  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

GoRouter createRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    routes: <RouteBase>[
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
        routes: [
          GoRoute(
            path: 'password-recovery',
            builder: (context, state) => const PasswordRecoveryScreen(),
            routes: [
              GoRoute(
                path: 'change-password',
                builder: (context, state) => const ChangePasswordScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
    ],
    redirect: (BuildContext context, GoRouterState state) {
      final authState = context.read<AuthCubit>().state;
      final location = state.matchedLocation;

      // Allow access to password recovery screens without authentication
      if (location == '/login/password-recovery' || location == '/login/password-recovery/change-password') {
        return null;
      }

      // Si el usuario NO está autenticado y NO está en la página de login, lo mandamos a /login.
      if (authState is! Authenticated && location != '/login') {
        return '/login';
      }

      // Si el usuario SÍ está autenticado y está en la página de login, lo mandamos a /home.
      if (authState is Authenticated && location == '/login') {
        return '/home';
      }

      // En cualquier otro caso, no hacemos nada.
      return null;
    },
  );
}
