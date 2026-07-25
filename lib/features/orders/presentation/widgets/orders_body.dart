import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';

import 'orders_tabs.dart';
import 'store_status_card.dart';

/// Section: the orders screen body.
///
/// Stacks the header, the store status card, the tab bar and the content area.
/// It owns whether the store is active and which tab is selected so the toggle
/// and tabs stay in sync: while the store is closed the closed-state view is
/// shown regardless of the selected tab. Toggling persists to the backend
/// (the vendor's `is_open`/`accepting_orders` flag); the initial value comes
/// from [initialIsOpen] rather than its own fetch, since the parent
/// [OrdersScreen] already fetches the vendor's profile (for the app bar) and
/// that response carries the same flag — re-fetching it here would just be a
/// second, redundant `GET /api/v1/vendor/profile` for the same data. The
/// in-preparation badge count is the real fetched count reported up by
/// [InPreparationTab] via [OrdersTabs.onInPreparationCountChanged].
class OrdersBody extends StatefulWidget {
  const OrdersBody({super.key, this.authRepository, this.initialIsOpen});

  /// Test-only injection seam.
  final VendorAuthRepository? authRepository;

  /// The vendor's open/closed flag as already known by the parent (from its
  /// own profile fetch). Null while that fetch is still in flight — the
  /// switch stays closed until it arrives via [didUpdateWidget].
  final bool? initialIsOpen;

  @override
  State<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends State<OrdersBody> {
  late final VendorAuthRepository _authRepository =
      widget.authRepository ?? VendorAuthRepository();

  bool _isStoreActive = false;
  int _selectedTab = 0;
  int _inPreparationCount = 0;
  bool _isUpdatingStoreStatus = false;
  bool _hasAppliedInitialIsOpen = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialIsOpen != null) {
      _isStoreActive = widget.initialIsOpen!;
      _hasAppliedInitialIsOpen = true;
    }
  }

  @override
  void didUpdateWidget(covariant OrdersBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent's profile fetch may still have been in flight at initState
    // time; apply its value the first time it arrives. Guarded so it never
    // re-applies afterwards and clobbers a toggle the vendor has since made.
    if (!_hasAppliedInitialIsOpen && widget.initialIsOpen != null) {
      _hasAppliedInitialIsOpen = true;
      setState(() => _isStoreActive = widget.initialIsOpen!);
    }
  }

  @override
  void dispose() {
    if (widget.authRepository == null) {
      _authRepository.dispose();
    }
    super.dispose();
  }

  /// Applies the toggle optimistically, then persists it; reverts and shows
  /// an error if the backend call fails, so the switch never claims a state
  /// the backend didn't actually accept.
  ///
  /// Ignores taps while a previous toggle is still in flight — without this,
  /// two overlapping requests can resolve out of order and stomp on each
  /// other's rollback, leaving the switch showing something the vendor never
  /// actually chose and that doesn't match backend truth.
  Future<void> _onStoreStatusChanged(bool value) async {
    if (_isUpdatingStoreStatus) return;

    final previous = _isStoreActive;
    setState(() {
      _isStoreActive = value;
      _isUpdatingStoreStatus = true;
    });

    try {
      await _authRepository.updateStoreStatus(value);
      if (!mounted) return;
      setState(() => _isUpdatingStoreStatus = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isStoreActive = previous;
        _isUpdatingStoreStatus = false;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(context.translate.orderActionErrorMessage)));
    }
  }

  void _onTabSelected(int index) => setState(() => _selectedTab = index);

  void _onInPreparationCountChanged(int count) {
    if (!mounted) return;
    setState(() => _inPreparationCount = count);
  }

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
                  isLoading: !_hasAppliedInitialIsOpen,
                ),
                const Gap(16),
                Expanded(
                  child: OrdersTabs(
                    isStoreActive: _isStoreActive,
                    isStoreStatusLoading: !_hasAppliedInitialIsOpen,
                    selectedIndex: _selectedTab,
                    onSelected: _onTabSelected,
                    inPreparationCount: _inPreparationCount,
                    onInPreparationCountChanged: _onInPreparationCountChanged,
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
