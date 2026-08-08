import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';

import '../screens/forgot_password_screen.dart';
import '../routes/auth_route_args.dart';

/// Owns "what screen comes next" for the auth flow, so no screen has to know
/// about another. Two reasons this layer exists rather than screens calling
/// `Navigator` themselves:
///
/// 1. Flow decisions are real logic worth isolating and testing — see
///    [completeLogin], which routes on `session.mustChangePassword`.
/// 2. `test/architecture/architecture_boundaries_test.dart` forbids
///    `pushNamed`, `pushNamedAndRemoveUntil`, `rootScaffoldMessengerKey`, and
///    `showDialog(` inside `presentation/screens/` and `presentation/widgets/`,
///    and names coordinators as where that work belongs.
///
/// Obtain one from `authFlowCoordinatorProvider` — never construct it inline,
/// or the injection seam the provider exists for is lost. Tests override the
/// provider.
///
/// A class that shows dialogs or drives pickers but navigates nowhere is a
/// *handler*, not a coordinator (see
/// `profile/presentation/controllers/edit_profile_handler.dart`).
class AuthFlowCoordinator {
  const AuthFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<void> openForgotPassword(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const ForgotPasswordScreen(),
    );
  }

  Future<void> openVerification(
    BuildContext context, {
    required VerificationRouteArgs args,
  }) {
    return navigator.pushNamed<void>(
      context,
      AppRoutes.verificationScreen,
      arguments: args,
    );
  }

  Future<void> openCreateNewPassword(
    BuildContext context, {
    required CreateNewPasswordRouteArgs args,
  }) {
    return navigator.pushNamed<void>(
      context,
      AppRoutes.createNewPasswordScreen,
      arguments: args,
    );
  }

  void returnToForgotPassword(BuildContext context) {
    navigator.pop(context);
  }

  Future<void> completeLogin(BuildContext context, VendorSession session) {
    final targetRoute = session.mustChangePassword
        ? AppRoutes.createNewPasswordScreen
        : AppRoutes.main;
    final arguments = session.mustChangePassword
        ? const CreateNewPasswordRouteArgs()
        : null;

    return navigator.pushNamedAndRemoveUntil<void>(
      context,
      targetRoute,
      (route) => false,
      arguments: arguments,
    );
  }

  Future<void> completePasswordChange(
    BuildContext context, {
    required bool isPasswordResetFlow,
  }) {
    return navigator.pushNamedAndRemoveUntil<void>(
      context,
      isPasswordResetFlow ? AppRoutes.loginScreen : AppRoutes.main,
      (route) => false,
    );
  }
}
