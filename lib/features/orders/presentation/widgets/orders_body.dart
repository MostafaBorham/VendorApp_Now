import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';

import 'orders_tabs.dart';
import 'store_status_card.dart';

class OrdersBody extends StatefulWidget {
  const OrdersBody({super.key, this.authRepository, this.initialIsOpen});

  final VendorAuthRepository? authRepository;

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
        ..showSnackBar(
          SnackBar(content: Text(context.translate.orderActionErrorMessage)),
        );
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
