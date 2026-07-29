import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/theme/text_styles.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/application/legal_content_providers.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/contracts/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/usecases/legal_content_use_cases.dart';

import '../coordinators/startup_coordinator.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.authRepository,
    this.legalContentRepository,
    this.startupCoordinator,
    // Long enough for the Lottie intro (~3s) plus a beat on the vendor label
    // before the first route takes over.
    this.bootstrapDelay = const Duration(milliseconds: 3600),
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

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;
  bool _showVendorLabel = false;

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
    _introController = AnimationController(vsync: this);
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
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary500Main,
      body: Stack(
        children: [
          Positioned.fill(
            child:
                widget.logoOverride ??
                Lottie.asset(
                  AppSvgIcons.splashAnimation,
                  controller: _introController,
                  fit: BoxFit.cover,
                  onLoaded: (composition) {
                    // onLoaded can fire again on rebuild; only start once.
                    if (_introController.duration != null) {
                      return;
                    }
                    _introController
                      ..duration = composition.duration
                      ..forward().whenComplete(() {
                        if (mounted) {
                          setState(() => _showVendorLabel = true);
                        }
                      });
                  },
                ),
          ),
          // The animation parks the logo at the composition's centre; per the
          // 390x844 design frame the label row sits 69px below that centre and
          // spans 301px.
          Align(
            alignment: const Alignment(0, 69 / 422),
            child: FractionallySizedBox(
              widthFactor: 301 / 390,
              child: AnimatedOpacity(
                opacity: _showVendorLabel ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: Row(
                  children: [
                    const Expanded(child: _LabelRule()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        context.translate.splashVendorLabel,
                        style: AppTextStyles.style20Bold.copyWith(
                          color: AppColors.white,
                        ),
                      ),
                    ),
                    const Expanded(child: _LabelRule()),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LabelRule extends StatelessWidget {
  const _LabelRule();

  @override
  Widget build(BuildContext context) => const Divider(
    color: AppColors.white,
    height: 1,
    thickness: 1,
  );
}
