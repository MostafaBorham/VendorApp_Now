import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';

import 'submissions_flow_coordinator.dart';

final submissionsFlowCoordinatorProvider =
    Provider<SubmissionsFlowCoordinator>((ref) {
      return SubmissionsFlowCoordinator(
        navigator: ref.read(appNavigatorProvider),
      );
    });
