import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';

import 'support_tickets_flow_coordinator.dart';

final supportTicketsFlowCoordinatorProvider =
    Provider<SupportTicketsFlowCoordinator>((ref) {
      return SupportTicketsFlowCoordinator(
        navigator: ref.read(appNavigatorProvider),
      );
    });
