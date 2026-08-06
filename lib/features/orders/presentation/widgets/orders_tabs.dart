import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'in_preparation_tab.dart';
import 'new_orders_tab.dart';
import 'orders_log.dart';
import 'store_closed_view.dart';

class OrdersTabs extends StatefulWidget {
  const OrdersTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.isStoreActive,
    required this.inPreparationCountListenable,
    required this.newCountListenable,
    this.isVisible = true,
    this.isStoreStatusLoading = false,
    this.onInPreparationCountChanged,
    this.onNewCountChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final ValueListenable<int> inPreparationCountListenable;
  final ValueListenable<int> newCountListenable;
  final bool isStoreActive;
  final bool isVisible;
  final bool isStoreStatusLoading;
  final ValueChanged<int>? onInPreparationCountChanged;
  final ValueChanged<int>? onNewCountChanged;

  @override
  State<OrdersTabs> createState() => _OrdersTabsState();
}

class _OrdersTabsState extends State<OrdersTabs>
    with SingleTickerProviderStateMixin {
  late final TabController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.selectedIndex,
    );
  }

  @override
  void didUpdateWidget(OrdersTabs oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedIndex != _controller.index) {
      _controller.index = widget.selectedIndex;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontSize: 14, fontWeight: FontWeight.w500);

    return Column(
      children: [
        TabBar(
          controller: _controller,
          onTap: widget.onSelected,
          labelColor: AppColors.primary500Main,
          unselectedLabelColor: AppColors.neutral200,
          labelStyle: labelStyle,
          unselectedLabelStyle: labelStyle,
          labelPadding: EdgeInsetsDirectional.zero,
          indicatorColor: AppColors.primary500Main,
          indicatorWeight: 1,
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: AppColors.neutral200,
          dividerHeight: 1,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          tabs: [
            ValueListenableBuilder<int>(
              valueListenable: widget.newCountListenable,
              builder: (context, count, child) => TapWithCount(
                tabLabel: context.translate.ordersTabNew,
                isTabSelected: ifTapSelected(0),
                count: count > 0 ? count : null,
              ),
            ),
            ValueListenableBuilder<int>(
              valueListenable: widget.inPreparationCountListenable,
              builder: (context, count, _) => TapWithCount(
                tabLabel: context.translate.ordersTabInPreparation,
                isTabSelected: ifTapSelected(1),
                count: count > 0 ? count : null,
              ),
            ),
            TapWithCount(
              tabLabel: context.translate.ordersTabLog,
              isTabSelected: ifTapSelected(2),
            ),
          ],
        ),

        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildContent() {
    return TabBarView(
      controller: _controller,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _gatedByStoreStatus(
          NewOrdersTab(
            isActive: widget.isVisible && widget.selectedIndex == 0,
            onCountChanged: widget.onNewCountChanged,
          ),
        ),
        // In Preparation is intentionally NOT gated by store status: orders
        // already being prepared still need managing after the store closes,
        // so this tab's content stays visible whatever the store status is.
        InPreparationTab(
          onCountChanged: widget.onInPreparationCountChanged,
          isActive: widget.isVisible && widget.selectedIndex == 1,
        ),
        const OrdersLogTab(),
      ],
    );
  }

  /// Shows [child] only when the store is open — a spinner while the status is
  /// still resolving, the closed-view while it's closed. Used for every tab
  /// except In Preparation.
  Widget _gatedByStoreStatus(Widget child) {
    if (widget.isStoreStatusLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (!widget.isStoreActive) {
      return const StoreClosedView();
    }
    return child;
  }

  bool ifTapSelected(int index) {
    return _controller.index == index;
  }
}

class TapWithCount extends StatelessWidget {
  const TapWithCount({
    super.key,
    this.count,
    required this.isTabSelected,
    required this.tabLabel,
  });
  final int? count;
  final String tabLabel;
  final bool isTabSelected;
  @override
  Widget build(BuildContext context) {
    return Tab(
      child: Row(
        spacing: 6,
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: .start,
        children: [
          Expanded(flex: 5, child: Text(tabLabel, textAlign: TextAlign.center)),
          if (count != null)
            Expanded(
              child: _CountBadge(count: count!, isSelectd: isTabSelected),
            ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count, required this.isSelectd});

  final int count;
  final bool isSelectd;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: isSelectd
          ? AppColors.primary500Main
          : AppColors.neutral200,
      child: CommonText(
        '$count',
        fontSize: 12,
        weight: FontWeight.w700,
        color: AppColors.white,
      ),
    );
  }
}
