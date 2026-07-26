import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/widgets/action_toast.dart';
import 'package:nowdelivery_vendor_app/features/auth/application/auth_providers.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/contracts/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/usecases/auth_use_cases.dart';

import 'orders_tabs.dart';
import 'store_status_card.dart';

class OrdersBody extends ConsumerStatefulWidget {
  const OrdersBody({
    super.key,
    this.authRepository,
    this.initialIsOpen,
    this.isStoreStatusLoading = false,
    this.isVisible = true,
  });
  final VendorAuthRepositoryContract? authRepository;
  final bool? initialIsOpen;
  final bool isStoreStatusLoading;
  final bool isVisible;

  @override
  ConsumerState<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends ConsumerState<OrdersBody> {
  bool _isStoreActive = true;
  int _selectedTab = 0;
  final ValueNotifier<int> _inPreparationCountNotifier = ValueNotifier<int>(0);
  bool _isUpdatingStoreStatus = false;

  bool? _lastAppliedInitialIsOpen;

  @override
  void initState() {
    super.initState();
    _applyInitialIsOpenIfChanged();
  }

  @override
  void dispose() {
    _inPreparationCountNotifier.dispose();
    super.dispose();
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
        ActionToast.show(context, context.translate.orderActionErrorMessage);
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
      ActionToast.show(context, context.translate.orderActionErrorMessage);
    }
  }

  void _onTabSelected(int index) => setState(() => _selectedTab = index);

  void _onInPreparationCountChanged(int count) {
    if (!mounted || _inPreparationCountNotifier.value == count) return;
    _inPreparationCountNotifier.value = count;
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
                  isLoading: widget.isStoreStatusLoading,
                ),
                const Gap(16),
                Expanded(
                  child: OrdersTabs(
                    isVisible: widget.isVisible,
                    isStoreActive: _isStoreActive,
                    isStoreStatusLoading: widget.isStoreStatusLoading,
                    selectedIndex: _selectedTab,
                    onSelected: _onTabSelected,
                    inPreparationCountListenable: _inPreparationCountNotifier,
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
