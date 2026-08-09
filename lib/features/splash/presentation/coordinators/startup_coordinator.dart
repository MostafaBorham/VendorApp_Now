import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/entities/vendor_session.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/usecases/application_information_use_cases.dart';

import '../../../auth/presentation/routes/auth_route_args.dart';

enum StartupDestinationKind { login, main, createNewPassword }

class StartupDestination {
  const StartupDestination._(this.kind, {this.arguments});

  const StartupDestination.login() : this._(StartupDestinationKind.login);

  const StartupDestination.main() : this._(StartupDestinationKind.main);

  const StartupDestination.createNewPassword({
    CreateNewPasswordRouteArgs? arguments,
  }) : this._(
         StartupDestinationKind.createNewPassword,
         arguments:
             arguments ??
             const CreateNewPasswordRouteArgs(isPasswordResetFlow: false),
       );

  final StartupDestinationKind kind;
  final Object? arguments;

  String get routeName {
    switch (kind) {
      case StartupDestinationKind.login:
        return AppRoutes.loginScreen;
      case StartupDestinationKind.main:
        return AppRoutes.main;
      case StartupDestinationKind.createNewPassword:
        return AppRoutes.createNewPasswordScreen;
    }
  }
}

class StartupCoordinator {
  StartupCoordinator({
    required this.restoreSessionUseCase,
    required this.navigator,
    this.prefetchApplicationInformationUseCase,
  });

  final RestoreVendorSessionUseCase restoreSessionUseCase;
  final PrefetchApplicationInformationUseCase? prefetchApplicationInformationUseCase;
  final AppNavigator navigator;

  void prefetch() {
    prefetchApplicationInformationUseCase?.call();
  }

  Future<StartupDestination> resolveDestination() async {
    try {
      final result = await restoreSessionUseCase();
      final failure = result.failureOrNull;
      if (failure != null) {
        return _destinationForFailure(failure);
      }

      return _destinationForSession(result.dataOrNull);
    } on AppFailure catch (error) {
      return _destinationForFailure(error);
    } catch (_) {
      return const StartupDestination.main();
    }
  }

  Future<void> navigateFromSplash(BuildContext context) async {
    final destination = await resolveDestination();
    if (!context.mounted) {
      return;
    }
    await navigateToDestination(context, destination);
  }

  Future<void> navigateToDestination(
    BuildContext context,
    StartupDestination destination,
  ) async {
    if (!context.mounted) {
      return;
    }

    await navigator.pushNamedAndRemoveUntil<void>(
      context,
      destination.routeName,
      (route) => false,
      arguments: destination.arguments,
    );
  }

  StartupDestination _destinationForFailure(AppFailure failure) {
    return failure.isSuspendedFailure
        ? const StartupDestination.login()
        : const StartupDestination.main();
  }

  StartupDestination _destinationForSession(VendorSession? session) {
    if (session == null) {
      return const StartupDestination.login();
    }

    if (session.mustChangePassword) {
      return const StartupDestination.createNewPassword();
    }

    return const StartupDestination.main();
  }
}
