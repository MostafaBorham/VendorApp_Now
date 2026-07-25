import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'in_preparation_tab.dart';
import 'new_orders_tab.dart';
import 'orders_log.dart';
import 'store_closed_view.dart';

/// Section: the orders tab bar.
///
/// A thin wrapper around Flutter's built-in [TabBar]: three equal-width tabs —
/// "New Orders", "In Preparation" (with a count badge) and "Orders Log". The
/// selected tab is green with a green underline indicator while the others are
/// muted, and a thin baseline runs full width beneath them.
///
/// The widget is controlled by the parent: [selectedIndex] drives the active
/// tab and [onSelected] reports taps, so the surrounding screen can decide
/// which content to show.
class OrdersTabs extends StatefulWidget {
  const OrdersTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.isStoreActive,
    this.isStoreStatusLoading = false,
    this.inPreparationCount = 0,
    this.onInPreparationCountChanged,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final int inPreparationCount;
  final bool isStoreActive;

  /// True until the vendor's real open/closed flag has arrived from the
  /// backend — [isStoreActive] is just its caller's placeholder default
  /// until then, so rendering it as a confirmed "closed" state would flash
  /// the wrong content (and, once the real value lands and flips it to
  /// active, make the order tabs appear to freshly "load" a moment later).
  final bool isStoreStatusLoading;

  /// Reports the "In Progress" tab's real fetched order count back up to the
  /// parent, which owns [inPreparationCount] — the single source of truth
  /// for the badge shown here.
  final ValueChanged<int>? onInPreparationCountChanged;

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
    // Mirror an externally driven selection back onto the controller.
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
          // indicatorPadding: EdgeInsetsDirectional.zero,
          // Thin full-width baseline beneath the tabs.
          dividerColor: AppColors.neutral200,
          dividerHeight: 1,
          // Flat look to match the design — no ink ripple.
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          tabs: [
            TapWithCount(
              tabLabel: context.translate.ordersTabNew,
              isTabSelected: ifTapSelected(0),
            ),
            TapWithCount(
              tabLabel: context.translate.ordersTabInPreparation,
              isTabSelected: ifTapSelected(1),
              count: widget.inPreparationCount > 0 ? widget.inPreparationCount : null,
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
    // The real open/closed flag hasn't arrived yet — show a neutral loading
    // state rather than asserting "closed", which isn't confirmed true.
    if (widget.isStoreStatusLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    // While the store is closed no orders can arrive, so the closed-state view
    // takes over the whole content area for every tab.
    if (!widget.isStoreActive) {
      return const StoreClosedView();
    }
    return TabBarView(
      controller: _controller,
      // Tab switching is driven only by the tab bar (see the class doc) —
      // without this, the PageView underneath accepts horizontal drags/mouse
      // wheel scroll on its own, silently moving `_controller.index` without
      // going through [widget.onSelected]. The parent's `selectedIndex` is
      // then out of sync with the controller, and the next unrelated rebuild
      // (e.g. the in-preparation count ticking from a background poll) hits
      // `didUpdateWidget`'s mirroring check and snaps the tab bar to whatever
      // the drift landed on — reliably the last tab, since same-direction
      // wheel/drag deltas clamp there. Disabling swipe entirely removes the
      // drift instead of just resyncing after the fact.
      physics: const NeverScrollableScrollPhysics(),
      children: [
        const NewOrdersTab(),
        InPreparationTab(onCountChanged: widget.onInPreparationCountChanged),
        const OrdersLogTab(),
      ],
    );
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

/// Small grey circular badge showing the number of orders in preparation.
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
