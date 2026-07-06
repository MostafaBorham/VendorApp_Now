import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'orders_tabs.dart';
import 'store_status_card.dart';

/// Section: the orders screen body.
///
/// Stacks the header, the store status card, the tab bar and the content area.
/// It owns whether the store is active and which tab is selected so the toggle
/// and tabs stay in sync: while the store is closed the closed-state view is
/// shown regardless of the selected tab.
class OrdersBody extends StatefulWidget {
  const OrdersBody({super.key});

  @override
  State<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends State<OrdersBody> {
  bool _isStoreActive = false;
  int _selectedTab = 0;

  static const int _inPreparationCount = 8;

  void _onStoreStatusChanged(bool value) =>
      setState(() => _isStoreActive = value);

  void _onTabSelected(int index) => setState(() => _selectedTab = index);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 18),
            child: Column(
              children: [
                const Gap(16),
                StoreStatusCard(
                  isActive: _isStoreActive,
                  onChanged: _onStoreStatusChanged,
                ),
                const Gap(16),
                Expanded(
                  child: OrdersTabs(
                    isStoreActive: _isStoreActive,
                    selectedIndex: _selectedTab,
                    onSelected: _onTabSelected,
                    inPreparationCount: _inPreparationCount,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
