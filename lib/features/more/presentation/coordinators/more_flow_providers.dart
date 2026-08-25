import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/di/session_providers.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/di/auth_providers.dart';

import 'more_flow_coordinator.dart';
import 'more_logout_coordinator.dart';

final moreLogoutCoordinatorProvider = Provider<MoreLogoutCoordinator>((ref) {
  return MoreLogoutCoordinator(
    logoutUseCase: ref.read(logoutVendorUseCaseProvider),
    sessionCoordinator: ref.read(appSessionCoordinatorProvider),
  );
});

final moreFlowCoordinatorProvider = Provider<MoreFlowCoordinator>((ref) {
  return MoreFlowCoordinator(
    ref: ref,
    navigator: ref.read(appNavigatorProvider),
    logoutCoordinator: ref.read(moreLogoutCoordinatorProvider),
  );
});
