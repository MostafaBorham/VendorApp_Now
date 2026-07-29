import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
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
    this.onStoreStatusPersisted,
  });
  final VendorAuthRepositoryContract? authRepository;
  final bool? initialIsOpen;
  final bool isStoreStatusLoading;
  final bool isVisible;
  final VoidCallback? onStoreStatusPersisted;

  @override
  ConsumerState<OrdersBody> createState() => _OrdersBodyState();
}

class _OrdersBodyState extends ConsumerState<OrdersBody> {
  int _selectedTab = 0;
  final ValueNotifier<int> _inPreparationCountNotifier = ValueNotifier<int>(0);
  final ValueNotifier<int> _newCountNotifier = ValueNotifier<int>(0);
  bool _isUpdatingStoreStatus = false;
  bool? _pendingStoreStatus;

  @override
  void dispose() {
    _inPreparationCountNotifier.dispose();
    _newCountNotifier.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant OrdersBody oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_pendingStoreStatus != null &&
        widget.initialIsOpen == _pendingStoreStatus &&
        mounted) {
      setState(() => _pendingStoreStatus = null);
    }
  }

  bool get _effectiveStoreStatus =>
      _pendingStoreStatus ?? widget.initialIsOpen ?? true;

  Future<void> _onStoreStatusChanged(bool value) async {
    if (_isUpdatingStoreStatus) return;

    setState(() {
      _pendingStoreStatus = value;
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
          _pendingStoreStatus = null;
          _isUpdatingStoreStatus = false;
        });
        AppToast.showError(context, context.translate.orderActionErrorMessage);
        return;
      }
      widget.onStoreStatusPersisted?.call();
      if (!mounted) return;
      setState(() => _isUpdatingStoreStatus = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _pendingStoreStatus = null;
        _isUpdatingStoreStatus = false;
      });
      AppToast.showError(context, context.translate.orderActionErrorMessage);
    }
  }

  void _onTabSelected(int index) => setState(() => _selectedTab = index);

  void _onInPreparationCountChanged(int count) {
    if (!mounted || _inPreparationCountNotifier.value == count) return;
    _inPreparationCountNotifier.value = count;
  }

  void _onNewCountChanged(int count) {
    if (!mounted || _newCountNotifier.value == count) return;
    _newCountNotifier.value = count;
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
                  isActive: _effectiveStoreStatus,
                  onChanged: _onStoreStatusChanged,
                  isLoading:
                      widget.isStoreStatusLoading || _isUpdatingStoreStatus,
                ),
                const Gap(16),
                Expanded(
                  child: OrdersTabs(
                    isVisible: widget.isVisible,
                    isStoreActive: _effectiveStoreStatus,
                    isStoreStatusLoading:
                        widget.isStoreStatusLoading || _isUpdatingStoreStatus,
                    selectedIndex: _selectedTab,
                    onSelected: _onTabSelected,
                    inPreparationCountListenable: _inPreparationCountNotifier,
                    onInPreparationCountChanged: _onInPreparationCountChanged,
                    newCountListenable: _newCountNotifier,
                    onNewCountChanged: _onNewCountChanged,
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
