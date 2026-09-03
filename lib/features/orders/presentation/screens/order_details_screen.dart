import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/orders/di/orders_providers.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/repositories/vendor_orders_repository.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/entities/order_timeline_entry.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_queries.dart';
import 'package:nowdelivery_vendor_app/features/orders/domain/usecases/orders_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/mappers/order_timeline_step_mapper.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/action_bar.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_activity_section.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_detail_line_item.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_summary_card.dart';

enum OrderDecision { approved, rejected }

class OrderDetailsScreen extends ConsumerStatefulWidget {
  const OrderDetailsScreen({
    super.key,
    required this.order,
    this.inPreparation = false,
    this.waitingForCourier = false,
    this.showItemAvailability = false,
    this.readOnly = false,
    this.repository,
  });

  final OrderModel order;
  final bool inPreparation;
  final bool waitingForCourier;
  final bool showItemAvailability;

  /// Hides the approve/reject action bar (order log entries are history only).
  final bool readOnly;
  final VendorOrdersRepository? repository;

  @override
  ConsumerState<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends ConsumerState<OrderDetailsScreen> {
  bool get _hasTimeline =>
      widget.order.status.isNotEmpty && widget.order.status != 'pending';

  List<OrderTimelineEntry> _timeline = [];
  bool _isLoadingTimeline = false;

  FetchOrderTimelineUseCase get _fetchOrderTimelineUseCase {
    final repository = widget.repository;
    if (repository != null) {
      return FetchOrderTimelineUseCase(repository);
    }
    return ref.read(fetchOrderTimelineUseCaseProvider);
  }

  @override
  void initState() {
    super.initState();
    if (_hasTimeline) {
      _loadTimeline();
    }
  }

  Future<void> _loadTimeline() async {
    setState(() => _isLoadingTimeline = true);

    final result = await _fetchOrderTimelineUseCase(
      FetchOrderTimelineQuery(orderId: OrderId.parse(widget.order.uuid)),
    );
    final timeline = result.dataOrNull ?? const <OrderTimelineEntry>[];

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
    final steps = OrderTimelineStepMapper.toSteps(context, _timeline);

    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: const CommonAppBarWithBackButton(),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 0),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, i) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                        showAvailability: widget.showItemAvailability,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: widget.readOnly
          ? null
          : SafeArea(
        top: false,
            child: ActionBar(
                isPreparation: widget.inPreparation,
                waitingForCourier: widget.waitingForCourier,
                onApprove: () =>
                    Navigator.of(context).pop(OrderDecision.approved),
                onReject: () => Navigator.of(context).pop(OrderDecision.rejected),
              ),
          ),
    );
  }
}