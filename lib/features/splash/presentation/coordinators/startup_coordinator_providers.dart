import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/di/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/application_information/di/application_information_providers.dart';

import 'startup_coordinator.dart';

final startupCoordinatorProvider = Provider<StartupCoordinator>((ref) {
  return StartupCoordinator(
    restoreSessionUseCase: ref.read(restoreVendorSessionUseCaseProvider),
    prefetchApplicationInformationUseCase: ref.read(
      prefetchApplicationInformationUseCaseProvider,
    ),
    navigator: ref.read(appNavigatorProvider),
  );
});
