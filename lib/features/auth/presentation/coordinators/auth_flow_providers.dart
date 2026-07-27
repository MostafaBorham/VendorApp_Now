import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';

import 'auth_flow_coordinator.dart';

final authFlowCoordinatorProvider = Provider<AuthFlowCoordinator>((ref) {
  return AuthFlowCoordinator(navigator: ref.read(appNavigatorProvider));
});
