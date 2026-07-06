import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/action_bar.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_activity_section.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_detail_line_item.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_summary_card.dart';

/// The vendor's decision returned when leaving the order-details screen.
enum OrderDecision { approved, rejected }

/// Screen: full details of a new order — line items, the cost summary and the
/// approve / reject actions. Opened from the "Order Details" button on a
/// new-order card; pops with an [OrderDecision] when the vendor acts.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.inPreparation = false,
    this.waitingForCourier = false,
    this.showComments = false,
  });

  final OrderModel order;
  final bool inPreparation;
  final bool waitingForCourier;
  final bool showComments;
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  // Per-item availability, owned here so the toggles are interactive.
  late final List<bool> _availability = [
    for (final item in widget.order.items) item.isAvailable,
  ];

  @override
  Widget build(BuildContext context) {
    final items = widget.order.items;
    final summary = widget.order.summary;

    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: const CommonAppBarWithBackButton(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
        children: [
          for (int i = 0; i < items.length; i++) ...[
            if (i > 0)
              const Divider(
                height: 2,
                thickness: 2,
                color: AppColors.neutral300,
              ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: OrderDetailLineItem(
                item: items[i],
                isAvailable: widget.inPreparation ? null : _availability[i],
                onAvailabilityChanged: widget.inPreparation
                    ? null
                    : (value) => setState(() => _availability[i] = value),
              ),
            ),
          ],
          if (summary != null) ...[
            const Gap(8),
            CommonText(
              context.translate.orderSummaryTitle,
              fontSize: 20,
              weight: FontWeight.w500,
              color: AppColors.neutral1200,
            ),
            const Gap(16),
            OrderSummaryCard(summary: summary),
            if (widget.showComments) const Gap(16),
            if (widget.showComments)
              OrderActivitySection(
                comment: CustomerComment(
                  name: 'Dunya Khaled',
                  date: '25/5/2023',
                  rating: 4,
                  comment: 'Honestly, the device is amazing...',
                ),
                steps: [
                  OrderTrackingStep(
                    title: 'Step Name',
                    description: 'Description',
                    status: StepStatus.completed,
                    icon: Icons.calendar_today_outlined,
                  ),
                  OrderTrackingStep(
                    title: 'Step Name',
                    description: 'Description',
                    status: StepStatus.current,
                    icon: Icons.shopping_bag_outlined,
                    accentColor: AppColors.color_1ED29C,
                  ),
                  // ...
                ],
              ),
          ],
        ],
      ),
      bottomNavigationBar: ActionBar(
        isPrepatation: widget.inPreparation,
        waitingForCourier: widget.waitingForCourier,
        onApprove: () => Navigator.of(context).pop(OrderDecision.approved),
        onReject: () => Navigator.of(context).pop(OrderDecision.rejected),
      ),
    );
  }
}
