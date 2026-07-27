import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/models/vendor_session.dart';

import '../pages/forgot_password_screen.dart';
import '../routes/auth_route_args.dart';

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

  Future<void> returnToForgotPassword(BuildContext context) async {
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
