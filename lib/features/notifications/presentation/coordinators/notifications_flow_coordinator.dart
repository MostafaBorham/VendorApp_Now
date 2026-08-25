import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/navigation/app_navigator.dart';
import 'package:nowdelivery_vendor_app/core/navigation/navigation_providers.dart';
import 'package:nowdelivery_vendor_app/core/route/app_routes.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/features/notifications/domain/entities/vendor_notification.dart';
import 'package:nowdelivery_vendor_app/features/notifications/presentation/screens/notification_preferences_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/screens/order_details_screen.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/order_model.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/ticket_chat_screen.dart';

class NotificationsFlowCoordinator {
  const NotificationsFlowCoordinator({required this.navigator});

  final AppNavigator navigator;

  Future<void> handleTap(
    BuildContext context,
    VendorNotification notification,
  ) async {
    final payload = notification.payload;
    await payload.when(
      order: (order) async {
        final orderNumber = order.orderNumber?.isNotEmpty == true
            ? order.orderNumber!
            : (order.orderId != null ? '#${order.orderId}' : '#');
        final orderModel = OrderModel(
          orderNumber: orderNumber,
          location: order.location ?? '',
          total: order.total ?? 0,
        );
        return navigator.pushPage<void>(
          context,
          (_) => OrderDetailsScreen(order: orderModel, readOnly: true),
        );
      },
      ticket: (ticket) async {
        final ticketId = ticket.ticketId ?? 0;
        final ticketNumber = ticket.ticketNumber?.isNotEmpty == true
            ? ticket.ticketNumber!
            : (ticketId != 0 ? '#$ticketId' : '');
        final supportTicket = SupportTicket(
          id: ticketId,
          number: ticketNumber,
          preview: ticket.preview ?? '',
        );
        return navigator.pushPage<void>(
          context,
          (_) => TicketChatScreen(ticket: supportTicket),
        );
      },
      account: (_) {
        return navigator.pushPage<void>(context, (_) => const ProfileScreen());
      },
      wallet: (wallet) async {
        showMessage(context, context.translate.notificationsNavWallet);
        return navigator.pushPage<void>(context, (_) => const ProfileScreen());
      },
      catalog: (catalog) async {
        return showNotificationCardView(context, notification);
      },
      violation: (violation) async {
        showMessage(context, context.translate.notificationsNavViolations);
        return navigator.pushPage<void>(context, (_) => const ProfileScreen());
      },
      system: (system) async {
        showMessage(
          context,
          context.translate.notificationsSystemAnnouncement(system.title ?? ''),
        );
        return navigator.pushPage<void>(context, (_) => const ProfileScreen());
      },
      unknown: (_) async {
        showMessage(context, context.translate.notificationsNoDetailsPage);
      },
    );
  }

  Future<bool?> askConfirmDelete(BuildContext context) async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: CommonText(
            context.translate.notificationsDeleteTitle,
            fontSize: 18,
            weight: FontWeight.w700,
            color: AppColors.neutral1200,
          ),
          content: CommonText(
            context.translate.notificationsDeleteMessage,
            fontSize: 14,
            weight: FontWeight.w400,
            color: AppColors.neutral700,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: CommonText(
                context.translate.commonCancel,
                color: AppColors.neutral700,
                fontSize: 14,
                weight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: CommonText(
                context.translate.notificationsDeleteConfirm,
                color: AppColors.danger,
                fontSize: 14,
                weight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<bool?> askConfirmMarkAll(BuildContext context, int count) async {
    return showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: CommonText(
            context.translate.notificationsMarkAllTitle,
            fontSize: 18,
            weight: FontWeight.w700,
            color: AppColors.neutral1200,
          ),
          content: CommonText(
            context.translate.notificationsMarkAllMessage('$count'),
            fontSize: 14,
            weight: FontWeight.w400,
            color: AppColors.neutral700,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: CommonText(
                context.translate.commonCancel,
                color: AppColors.neutral700,
                fontSize: 14,
                weight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: CommonText(
                context.translate.notificationsMarkAllConfirm,
                color: AppColors.primary500Main,
                fontSize: 14,
                weight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> showNotificationCardView(
    BuildContext context,
    VendorNotification notification,
  ) async {
    final locale = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat.yMd(
      locale,
    ).add_Hm().format(notification.createdAt.toLocal());

    final extraFields = <MapEntry<String, String>>[];
    final payload = notification.payload;
    final raw = notification.data;

    final catalogPayload = payload is CatalogNotificationPayload
        ? payload
        : null;
    if (catalogPayload != null) {
      final productName = catalogPayload.productName;
      if (productName != null && productName.isNotEmpty) {
        extraFields.add(
          MapEntry(context.translate.notificationsFieldProduct, productName),
        );
      }
      final sku = catalogPayload.sku;
      if (sku != null && sku.isNotEmpty) {
        extraFields.add(MapEntry(context.translate.notificationsFieldSku, sku));
      }
    }

    const subCategoryNameKeys = [
      'sub_category_name',
      'subCategoryName',
      'subcategory_name',
    ];
    const categoryNameKeys = ['category_name', 'categoryName'];
    const productNameKeys = ['product_name', 'productName'];
    const skuKeys = ['sku', 'SKU'];
    const nameKeys = ['name', 'label', 'title'];

    final alreadyHasProduct = extraFields.any(
      (e) => e.key == context.translate.notificationsFieldProduct,
    );
    final alreadyHasSku = extraFields.any(
      (e) => e.key == context.translate.notificationsFieldSku,
    );

    String? lookupValue(Iterable<String> keys) {
      for (final k in keys) {
        final value = raw[k];
        if (value != null && value.toString().isNotEmpty) {
          return value.toString();
        }
      }
      return null;
    }

    final subCategoryName = lookupValue(subCategoryNameKeys);
    final categoryName = lookupValue(categoryNameKeys);
    final productNameRaw = alreadyHasProduct
        ? null
        : lookupValue(productNameKeys);
    final skuRaw = alreadyHasSku ? null : lookupValue(skuKeys);
    final fallbackName = lookupValue(nameKeys);

    if (subCategoryName != null) {
      extraFields.add(
        MapEntry(
          context.translate.notificationsFieldSubCategory,
          subCategoryName,
        ),
      );
    }
    if (categoryName != null) {
      extraFields.add(
        MapEntry(context.translate.notificationsFieldCategory, categoryName),
      );
    }
    if (productNameRaw != null) {
      extraFields.add(
        MapEntry(context.translate.notificationsFieldProduct, productNameRaw),
      );
    }
    if (skuRaw != null) {
      extraFields.add(
        MapEntry(context.translate.notificationsFieldSku, skuRaw),
      );
    }
    if (fallbackName != null && extraFields.isEmpty) {
      extraFields.add(
        MapEntry(context.translate.notificationsFieldName, fallbackName),
      );
    }

    return showDialog<void>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppColors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
          title: CommonText(
            notification.title,
            fontSize: 18,
            weight: FontWeight.w700,
            color: AppColors.neutral1200,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CommonText(
                notification.body,
                fontSize: 14,
                weight: FontWeight.w400,
                color: AppColors.neutral700,
              ),
              if (extraFields.isNotEmpty) ...[
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.neutral100,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < extraFields.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 92,
                              child: CommonText(
                                '${extraFields[i].key}:',
                                fontSize: 12,
                                weight: FontWeight.w600,
                                color: AppColors.neutral700,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: CommonText(
                                extraFields[i].value,
                                fontSize: 12,
                                weight: FontWeight.w600,
                                color: AppColors.neutral1200,
                              ),
                            ),
                          ],
                        ),
                        if (i != extraFields.length - 1)
                          const SizedBox(height: 8),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              CommonText(
                formattedDate,
                fontSize: 12,
                weight: FontWeight.w500,
                color: AppColors.neutral500,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: CommonText(
                context.translate.commonCancel,
                color: AppColors.primary500Main,
                fontSize: 14,
                weight: FontWeight.w700,
              ),
            ),
          ],
        );
      },
    );
  }

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: CommonText(
          message,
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

  Future<void> openNotifications(BuildContext context) {
    return navigator.pushNamed<void>(context, AppRoutes.notificationsScreen);
  }

  Future<void> openNotificationPreferences(BuildContext context) {
    return navigator.pushPage<void>(
      context,
      (_) => const NotificationPreferencesScreen(),
    );
  }
}

final notificationsFlowCoordinatorProvider =
    Provider<NotificationsFlowCoordinator>((ref) {
      return NotificationsFlowCoordinator(
        navigator: ref.watch(appNavigatorProvider),
      );
    });
