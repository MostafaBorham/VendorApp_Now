import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/application/legal_content_providers.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/contracts/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/usecases/legal_content_use_cases.dart';
import 'package:svg_flutter/svg.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.authRepository,
    this.legalContentRepository,
    this.bootstrapDelay = const Duration(seconds: 2),
    this.logoOverride,
  });
  final VendorAuthRepositoryContract? authRepository;
  final LegalContentRepositoryContract? legalContentRepository;
  final Duration bootstrapDelay;
  final Widget? logoOverride;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  ProviderContainer _container() {
    try {
      return ProviderScope.containerOf(context, listen: false);
    } catch (_) {
      throw StateError(
        'SplashScreen requires ProviderScope or injected repositories.',
      );
    }
  }

  RestoreVendorSessionUseCase get _restoreSessionUseCase {
    final injectedRepository = widget.authRepository;
    if (injectedRepository != null) {
      return RestoreVendorSessionUseCase(injectedRepository);
    }
    return _container().read(restoreVendorSessionUseCaseProvider);
  }

  PrefetchLegalContentUseCase? get _prefetchLegalContentUseCase {
    final injectedRepository = widget.legalContentRepository;
    if (injectedRepository != null) {
      return PrefetchLegalContentUseCase(injectedRepository);
    }
    try {
      return _container().read(prefetchLegalContentUseCaseProvider);
    } on StateError {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _prefetchLegalContentUseCase?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(widget.bootstrapDelay);

    if (!mounted) {
      return;
    }

    late final String nextRoute;

    try {
      final result = await _restoreSessionUseCase();
      final failure = result.failureOrNull;
      if (failure != null) {
        nextRoute = failure.isSuspendedFailure
            ? AppRoutes.loginScreen
            : AppRoutes.main;
      } else {
        final session = result.dataOrNull;
        nextRoute = session == null
            ? AppRoutes.loginScreen
            : session.mustChangePassword
            ? AppRoutes.createNewPasswordScreen
            : AppRoutes.main;
      }
    } on AppFailure catch (error) {
      nextRoute = error.isSuspendedFailure
          ? AppRoutes.loginScreen
          : AppRoutes.main;
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'SplashScreen._bootstrap: restoreSession failed unexpectedly',
      );
      nextRoute = AppRoutes.main;
    }

    if (!mounted) {
      return;
    }

    Navigator.pushNamedAndRemoveUntil(context, nextRoute, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            widget.logoOverride ?? SvgPicture.asset(AppSvgIcons.splashLogoIcon),
            const SizedBox(height: 24),
            const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(strokeWidth: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}
