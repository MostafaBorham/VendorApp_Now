import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/pagination_scroll_controller.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'package:nowdelivery_vendor_app/features/notifications/di/notifications_providers.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/usecases/notifications_use_cases.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/coordinators/notifications_flow_coordinator.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/controllers/notifications_controller.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/widgets/notification_card.dart';

import '../widgets/notifications_body.dart';
import '../widgets/notifications_empty_state.dart';
import '../widgets/notifications_error_state.dart';
import '../widgets/notifications_skeleton.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen>
    with WidgetsBindingObserver {
  static const double _loadMoreThreshold = 200;
  late final PaginationScrollController _paginationController;
  NotificationsController? _controller;

  FetchNotificationsPageUseCase get _fetchPageUseCase =>
      ref.read(fetchNotificationsPageUseCaseProvider);
  MarkNotificationReadUseCase get _markReadUseCase =>
      ref.read(markNotificationReadUseCaseProvider);
  DeleteNotificationUseCase get _deleteUseCase =>
      ref.read(deleteNotificationUseCaseProvider);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _paginationController = PaginationScrollController(
      loadMoreThreshold: _loadMoreThreshold,
      onLoadMore: _handleLoadMore,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _controller = _createController();
        setState(() {});
        _controller!.initialize();
        final polling = ref.read(
          notificationsUnreadCounterServiceProvider.notifier,
        );
        polling.refresh();
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _controller?.loadNotifications();
      final polling = ref.read(
        notificationsUnreadCounterServiceProvider.notifier,
      );
      polling.refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _paginationController.dispose();
    _controller?.dispose();
    super.dispose();
  }

  void _handleLoadMore() {
    if (!mounted) return;
    _controller?.loadMore();
  }

  NotificationsController _createController() {
    final coordinator = ref.read(notificationsFlowCoordinatorProvider);
    final messages = NotificationsOperationMessages(
      loadMoreFailed: context.translate.notificationsOpLoadMoreFailed,
      markReadFailed: context.translate.notificationsOpMarkReadFailed,
      deleteFailed: context.translate.notificationsOpDeleteFailed,
    );
    return NotificationsController(
      fetchNotificationsPage: _fetchPageUseCase,
      markNotificationRead: _markReadUseCase,
      deleteNotification: _deleteUseCase,
      messages: messages,
      onMessage: (msg) {
        if (mounted) coordinator.showMessage(context, msg);
      },
      onUnreadCountBroadcast: (unread) {
        if (!mounted) return;
        final polling = ref.read(
          notificationsUnreadCounterServiceProvider.notifier,
        );
        polling.setStateExternal(unread);
      },
    );
  }

  Future<void> _onDeleteLongPress(NotificationItem item) async {
    final ctrl = _controller;
    final id = item.notificationId;
    if (ctrl == null || id == null || id.isEmpty) return;
    final coordinator = ref.read(notificationsFlowCoordinatorProvider);
    final messenger = ScaffoldMessenger.of(context);
    if (!mounted) return;
    await HapticFeedback.mediumImpact();
    if (!mounted) return;
    final confirmed = await coordinator.askConfirmDelete(context);
    if (confirmed != true) return;
    await ctrl.delete(id);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: CommonText(
          context.translate.notificationsSnackDeleted,
          color: AppColors.white,
          fontSize: 14,
          weight: FontWeight.w500,
        ),
        backgroundColor: AppColors.neutral1000,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _onRefresh() async {
    await _controller?.loadNotifications();
    final polling = ref.read(
      notificationsUnreadCounterServiceProvider.notifier,
    );
    await polling.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _controller;
    if (ctrl == null) {
      return const Scaffold(
        backgroundColor: AppColors.white,
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: _buildAppBar(ctrl),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: ctrl,
          builder: (context, _) => RefreshIndicator(
            color: AppColors.primary500Main,
            onRefresh: _onRefresh,
            child: _buildBody(ctrl),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(NotificationsController ctrl) {
    return CommonAppBarWithBackButton(
      title: context.translate.notificationsTitle,
    );
  }

  Widget _buildBody(NotificationsController ctrl) {
    final state = ctrl.state;
    if (state.isLoading) {
      return const NotificationsSkeleton();
    }
    if (state.hasError) {
      return NotificationsErrorState(
        isNetworkError: state.isNetworkError,
        onRetry: ctrl.loadNotifications,
      );
    }
    if (state.items.isEmpty) {
      return const NotificationsEmptyState();
    }
    return Column(
      children: [
        const Divider(height: 1, color: AppColors.neutral100),
        Expanded(
          child: NotificationsBody(
            items: state.items,
            hasMore: state.hasMore,
            isLoadingMore: state.isLoadingMore,
            scrollController: _paginationController.scrollController,
            onTap: _onNotificationTap,
            onLongPress: _onDeleteLongPress,
            onRetry: ctrl.loadNotifications,
          ),
        ),
      ],
    );
  }

  Future<void> _onNotificationTap(NotificationItem item) async {
    final ctrl = _controller;
    if (ctrl == null) return;
    final id = item.notificationId;
    if (id != null && id.isNotEmpty && item.isUnread) {
      ctrl.markRead(id);
    }
    final raw = _rawVendorNotification(item, ctrl);
    if (raw == null) return;
    final coordinator = ref.read(notificationsFlowCoordinatorProvider);
    await coordinator.handleTap(context, raw);
  }

  VendorNotification? _rawVendorNotification(
    NotificationItem item,
    NotificationsController ctrl,
  ) {
    final id = item.notificationId;
    if (id == null || id.isEmpty) return null;
    try {
      return ctrl.state.items.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }
}
