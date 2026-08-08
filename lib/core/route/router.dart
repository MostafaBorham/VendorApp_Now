import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/screens/create_new_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/screens/login_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/screens/verification_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/routes/auth_route_args.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/screens/main_screen.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/screens/suggestions_screen.dart';
import 'package:nowdelivery_vendor_app/features/splash/presentation/screens/splash_screen.dart';

import 'app_routes.dart';

abstract class AppRouter {
  static Route<dynamic> onGenerate(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.splashScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SplashScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.loginScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.createNewPasswordScreen:
        final args = settings.arguments;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => CreateNewPasswordScreen(
            args: args is CreateNewPasswordRouteArgs ? args : null,
          ),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.forgotPasswordScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.verificationScreen:
        final args = settings.arguments;
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => VerificationScreen(
            args: args is VerificationRouteArgs ? args : null,
          ),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.main:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const MainScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.suggestionsScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SuggestionsScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.notificationsScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const NotificationsScreen(),
        );
      ////////////////////////////////////////////////////////////////
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => _UnknownRouteScreen(routeName: settings.name),
        );
    }
  }
}

class _UnknownRouteScreen extends StatelessWidget {
  const _UnknownRouteScreen({required this.routeName});

  final String? routeName;

  @override
  Widget build(BuildContext context) {
    final label = routeName == null || routeName!.isEmpty
        ? 'unknown'
        : routeName!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Unknown route: $label', textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
