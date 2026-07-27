import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/application/legal_content_providers.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/contracts/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/usecases/legal_content_use_cases.dart';
import 'package:svg_flutter/svg.dart';

import '../coordinators/startup_coordinator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.authRepository,
    this.legalContentRepository,
    this.startupCoordinator,
    this.bootstrapDelay = const Duration(seconds: 2),
    this.logoOverride,
  });
  final VendorAuthRepositoryContract? authRepository;
  final LegalContentRepositoryContract? legalContentRepository;
  final StartupCoordinator? startupCoordinator;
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

  StartupCoordinator get _startupCoordinator {
    final injectedCoordinator = widget.startupCoordinator;
    if (injectedCoordinator != null) {
      return injectedCoordinator;
    }

    return StartupCoordinator(
      restoreSessionUseCase: _restoreSessionUseCase,
      prefetchLegalContentUseCase: _prefetchLegalContentUseCase,
      navigator: const AppNavigator(),
    );
  }

  @override
  void initState() {
    super.initState();
    _startupCoordinator.prefetch();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    await Future<void>.delayed(widget.bootstrapDelay);

    if (!mounted) {
      return;
    }

    try {
      await _startupCoordinator.navigateFromSplash(context);
    } on AppFailure catch (error) {
      final destination = error.isSuspendedFailure
          ? const StartupDestination.login()
          : const StartupDestination.main();
      if (!mounted) {
        return;
      }
      await _startupCoordinator.navigateToDestination(context, destination);
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'SplashScreen._bootstrap: restoreSession failed unexpectedly',
      );
      if (!mounted) {
        return;
      }
      await _startupCoordinator.navigateToDestination(
        context,
        const StartupDestination.main(),
      );
    }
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
