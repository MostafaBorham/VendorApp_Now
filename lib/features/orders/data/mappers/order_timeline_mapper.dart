import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import '../../presentation/widgets/order_activity_section.dart';
import '../models/order_timeline_entry.dart';

/// Maps the raw status-history rows fetched from the backend into the
/// [OrderTrackingStep]s the details screen renders.
///
/// Deliberately shows only statuses the order actually reached — never a
/// synthetic "upcoming" step for one it hasn't (and, for a rejected/cancelled
/// order, never will). A fixed "happy path" roadmap would misrepresent an
/// order that was cancelled before reaching, say, `preparing`.
class OrderTimelineMapper {
  static final DateFormat _timeFormat = DateFormat('h:mm a');

  static const _terminalStatuses = {'delivered', 'rejected', 'cancelled'};

  static List<OrderTrackingStep> toSteps(
    BuildContext context,
    List<OrderTimelineEntry> entries,
  ) {
    if (entries.isEmpty) return const [];

    final lastIsTerminal = _terminalStatuses.contains(entries.last.status);

    return [
      for (var i = 0; i < entries.length; i++)
        OrderTrackingStep(
          title: _title(context, entries[i].status),
          description: _description(context, entries[i]),
          status: (i == entries.length - 1 && !lastIsTerminal)
              ? StepStatus.current
              : StepStatus.completed,
          icon: _icon(entries[i].status),
          accentColor: entries[i].status == 'rejected' || entries[i].status == 'cancelled'
              ? AppColors.error
              : AppColors.primary500Main,
        ),
    ];
  }

  static String _title(BuildContext context, String status) {
    final t = context.translate;
    return switch (status) {
      'pending' => t.orderTimelineStatusPending,
      'accepted' => t.orderTimelineStatusAccepted,
      'preparing' => t.orderTimelineStatusPreparing,
      'ready' => t.orderTimelineStatusReady,
      'on_the_way' => t.orderTimelineStatusOnTheWay,
      'delivered' => t.orderTimelineStatusDelivered,
      'rejected' => t.orderTimelineStatusRejected,
      'cancelled' => t.orderTimelineStatusCancelled,
      _ => status,
    };
  }

  static String _description(BuildContext context, OrderTimelineEntry entry) {
    final at = entry.occurredAt;
    return at == null ? '' : _timeFormat.format(at);
  }

  static IconData _icon(String status) {
    return switch (status) {
      'pending' => Icons.receipt_long_outlined,
      'accepted' => Icons.check_circle_outline,
      'preparing' => Icons.soup_kitchen_outlined,
      'ready' => Icons.inventory_2_outlined,
      'on_the_way' => Icons.delivery_dining_outlined,
      'delivered' => Icons.task_alt,
      'rejected' => Icons.cancel_outlined,
      'cancelled' => Icons.cancel_outlined,
      _ => Icons.circle_outlined,
    };
  }
}
