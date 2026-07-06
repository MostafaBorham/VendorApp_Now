import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/create_new_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/forgot_password_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/login_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/pages/verification_screen.dart';
import 'package:nowdelivery_vendor_app/features/auth/presentation/widgets/vendor_auth_guard.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/main_screen.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/more/help/help_center_screen.dart';
import 'package:nowdelivery_vendor_app/features/home/presentation/more/suggestions/suggestions_screen.dart';
import 'package:nowdelivery_vendor_app/features/splash/presentation/pages/splash_screen.dart';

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
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const CreateNewPasswordScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.forgotPasswordScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ForgotPasswordScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.verificationScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VerificationScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.main:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const VendorAuthGuard(child: MainScreen()),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.suggestionsScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SuggestionsScreen(),
        );
      ////////////////////////////////////////////////////////////////
      case AppRoutes.helpCenterScreen:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HelpCenterScreen(),
        );
      ////////////////////////////////////////////////////////////////
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const SizedBox.shrink(),
        );
    }
  }
}
