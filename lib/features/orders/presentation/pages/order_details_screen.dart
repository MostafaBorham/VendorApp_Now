import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/mappers/order_timeline_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/models/order_timeline_entry.dart';
import 'package:nowdelivery_vendor_app/features/orders/data/repositories/vendor_orders_repository.dart';

import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/action_bar.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_activity_section.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_detail_line_item.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_summary_card.dart';

/// The vendor's decision returned when leaving the order-details screen.
enum OrderDecision { approved, rejected }

/// Screen: full details of an order — line items, the cost summary, the
/// tracking timeline (once the order has left `pending`) and the
/// approve/reject or ready-for-delivery actions. Opened from the "Order
/// Details" button on any order card; pops with an [OrderDecision] when the
/// vendor acts on a new order.
class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.inPreparation = false,
    this.waitingForCourier = false,
    this.repository,
  });

  final OrderModel order;
  final bool inPreparation;
  final bool waitingForCourier;

  /// Test-only injection seam.
  final VendorOrdersRepository? repository;

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late final VendorOrdersRepository _repository =
      widget.repository ?? VendorOrdersRepository();

  /// A brand-new order still awaiting the vendor's decision has no
  /// meaningful history yet — nothing reached beyond its own creation — so
  /// there is nothing worth fetching or showing here.
  bool get _hasTimeline => widget.order.status.isNotEmpty && widget.order.status != 'pending';

  List<OrderTimelineEntry> _timeline = [];
  bool _isLoadingTimeline = false;

  @override
  void initState() {
    super.initState();
    if (_hasTimeline) {
      _loadTimeline();
    }
  }

  @override
  void dispose() {
    if (widget.repository == null) {
      _repository.dispose();
    }
    super.dispose();
  }

  Future<void> _loadTimeline() async {
    setState(() => _isLoadingTimeline = true);

    final timeline = await _repository.fetchTimeline(widget.order.uuid);

    if (!mounted) return;
    setState(() {
      _timeline = timeline;
      _isLoadingTimeline = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.order.items;
    final summary = widget.order.summary;
    final steps = OrderTimelineMapper.toSteps(context, _timeline);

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
              child: OrderDetailLineItem(item: items[i]),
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
          ],
          if (_isLoadingTimeline) ...[
            const Gap(24),
            const Center(child: CircularProgressIndicator()),
          ] else if (steps.isNotEmpty) ...[
            const Gap(24),
            OrderTrackingSection(steps: steps),
          ],
        ],
      ),
      bottomNavigationBar: ActionBar(
        isPreparation: widget.inPreparation,
        waitingForCourier: widget.waitingForCourier,
        onApprove: () => Navigator.of(context).pop(OrderDecision.approved),
        onReject: () => Navigator.of(context).pop(OrderDecision.rejected),
      ),
    );
  }
}
