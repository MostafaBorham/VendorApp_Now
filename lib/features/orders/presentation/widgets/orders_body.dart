import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';

import 'orders_tabs.dart';
import 'store_status_card.dart';

class OrdersBody extends ConsumerStatefulWidget {
  const OrdersBody({super.key, this.authRepository, this.initialIsOpen});
  final VendorAuthRepositoryContract? authRepository;
  final bool? initialIsOpen;

  @override
  ConsumerState<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends ConsumerState<OrdersBody> {
  bool _isStoreActive = false;
  int _selectedTab = 0;
  int _inPreparationCount = 0;
  bool _isUpdatingStoreStatus = false;
  bool _hasAppliedInitialIsOpen = false;

  // The last value actually applied from the parent-supplied
  // `initialIsOpen` — distinct from `_isStoreActive`, which also moves
  // optimistically on a local toggle. Tracking this (instead of only ever
  // applying once) lets a *later*, genuinely different value from the
  // parent (a re-fetch after another device toggled the store, or the
  // backend force-closing it) still take effect instead of being ignored
  // forever after the first apply.
  bool? _lastAppliedInitialIsOpen;

  @override
  void initState() {
    super.initState();
    _applyInitialIsOpenIfChanged();
  }

  @override
  void didUpdateWidget(covariant OrdersBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    _applyInitialIsOpenIfChanged();
  }

  void _applyInitialIsOpenIfChanged() {
    final incoming = widget.initialIsOpen;
    if (incoming == null || incoming == _lastAppliedInitialIsOpen) return;

    _lastAppliedInitialIsOpen = incoming;
    _hasAppliedInitialIsOpen = true;
    // initState() can't call setState(); didUpdateWidget() runs after the
    // first build and needs to.
    if (mounted) {
      setState(() => _isStoreActive = incoming);
    } else {
      _isStoreActive = incoming;
    }
  }

  Future<void> _onStoreStatusChanged(bool value) async {
    if (_isUpdatingStoreStatus) return;

    final previous = _isStoreActive;
    setState(() {
      _isStoreActive = value;
      _isUpdatingStoreStatus = true;
    });

    try {
      final useCase = widget.authRepository != null
          ? UpdateVendorStoreStatusUseCase(widget.authRepository!)
          : ref.read(updateVendorStoreStatusUseCaseProvider);
      final result = await useCase(value);
      if (result case AppFailureResult<void>()) {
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
        return;
      }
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
