import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/application/legal_content_providers.dart';

import 'startup_coordinator.dart';

final startupCoordinatorProvider = Provider<StartupCoordinator>((ref) {
  return StartupCoordinator(
    restoreSessionUseCase: ref.read(restoreVendorSessionUseCaseProvider),
    prefetchLegalContentUseCase: ref.read(prefetchLegalContentUseCaseProvider),
    navigator: ref.read(appNavigatorProvider),
  );
});
