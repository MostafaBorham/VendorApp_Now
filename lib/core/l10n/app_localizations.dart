import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// Navigation message for wallet section
  ///
  /// In ar, this message translates to:
  /// **'سيتم توجيهك إلى المزيد… (الإشعارات المالية)'**
  String get notificationsNavWallet;

  /// Navigation message for catalog section
  ///
  /// In ar, this message translates to:
  /// **'سيتم توجيهك إلى الكتالوج…'**
  String get notificationsNavCatalog;

  /// Navigation message for violations section
  ///
  /// In ar, this message translates to:
  /// **'سيتم توجيهك إلى قسم المخالفات…'**
  String get notificationsNavViolations;

  /// System announcement notification title with title placeholder
  ///
  /// In ar, this message translates to:
  /// **'إشعار عام: {title}'**
  String notificationsSystemAnnouncement(String title);

  /// Message when no details page available
  ///
  /// In ar, this message translates to:
  /// **'لا توجد صفحة تفاصيل متاحة لهذا النوع من الإشعارات حالياً.'**
  String get notificationsNoDetailsPage;

  /// Delete notification dialog title
  ///
  /// In ar, this message translates to:
  /// **'حذف الإشعار'**
  String get notificationsDeleteTitle;

  /// Delete notification dialog message
  ///
  /// In ar, this message translates to:
  /// **'هل تريد بالتأكيد حذف هذا الإشعار؟ لا يمكن التراجع عن هذه العملية.'**
  String get notificationsDeleteMessage;

  /// Delete notification dialog confirm button
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get notificationsDeleteConfirm;

  /// Mark all as read dialog title
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get notificationsMarkAllTitle;

  /// Mark all as read dialog message with count placeholder
  ///
  /// In ar, this message translates to:
  /// **'سيتم تعليم {count} إشعار كمقروء. هل تريد المتابعة؟'**
  String notificationsMarkAllMessage(String count);

  /// Mark all as read dialog confirm button
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل'**
  String get notificationsMarkAllConfirm;

  /// Error when loading more notifications fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المزيد من الإشعارات.'**
  String get notificationsOpLoadMoreFailed;

  /// Error when marking notification as read fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر تعليم الإشعار كمقروء.'**
  String get notificationsOpMarkReadFailed;

  /// Error when marking all notifications as read fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر تعليم الإشعارات كمقروءة.'**
  String get notificationsOpMarkAllFailed;

  /// Error when deleting notification fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الإشعار.'**
  String get notificationsOpDeleteFailed;

  /// Snackbar message when notification is deleted
  ///
  /// In ar, this message translates to:
  /// **'تم حذف الإشعار.'**
  String get notificationsSnackDeleted;

  /// Snackbar message when all notifications are marked as read
  ///
  /// In ar, this message translates to:
  /// **'تم تعليم الإشعارات كمقروءة.'**
  String get notificationsSnackAllMarked;

  /// App bar action to read all notifications
  ///
  /// In ar, this message translates to:
  /// **'قراءة الكل'**
  String get notificationsAppBarReadAll;

  /// Filter option: all notifications
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get notificationsFilterAll;

  /// Filter option: unread notifications
  ///
  /// In ar, this message translates to:
  /// **'غير المقروءة'**
  String get notificationsFilterUnread;

  /// Filter option: read notifications
  ///
  /// In ar, this message translates to:
  /// **'المقروءة'**
  String get notificationsFilterRead;

  /// Category filter: all categories
  ///
  /// In ar, this message translates to:
  /// **'جميع الفئات'**
  String get notificationsCategoryAll;

  /// Category filter: orders
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get notificationsCategoryOrders;

  /// Category filter: wallet
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get notificationsCategoryWallet;

  /// Category filter: account
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get notificationsCategoryAccount;

  /// Category filter: catalog
  ///
  /// In ar, this message translates to:
  /// **'الكتالوج'**
  String get notificationsCategoryCatalog;

  /// Category filter: violations
  ///
  /// In ar, this message translates to:
  /// **'المخالفات'**
  String get notificationsCategoryViolations;

  /// Category filter: system
  ///
  /// In ar, this message translates to:
  /// **'النظام'**
  String get notificationsCategorySystem;

  /// Network error message
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالإنترنت. برجاء التحقق من اتصالك ثم المحاولة مرة أخرى.'**
  String get notificationsErrorNetwork;

  /// General load error message
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الإشعارات. برجاء المحاولة مرة أخرى.'**
  String get notificationsErrorLoad;

  /// Empty state title for notifications
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get notificationsEmptyTitle;

  /// Empty state subtitle for notifications
  ///
  /// In ar, this message translates to:
  /// **'ستظهر إشعاراتك هنا عند وصولها.'**
  String get notificationsEmptySubtitle;

  /// Notification preferences screen title
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get notificationsPrefsTitle;

  /// Error when saving notification preferences fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الإعدادات.'**
  String get notificationsPrefsSaveFailed;

  /// Error when loading notification preferences fails
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل إعدادات الإشعارات.'**
  String get notificationsPrefsLoadFailed;

  /// Empty state title for notification preferences
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إعدادات'**
  String get notificationsPrefsEmptyTitle;

  /// Empty state message for notification preferences
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إعدادات إشعارات متاحة حالياً.'**
  String get notificationsPrefsEmptyMsg;

  /// Description for orders notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات الطلبات والتوصيل.'**
  String get notificationsPrefsDescOrders;

  /// Description for wallet notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات المحفظة والمدفوعات.'**
  String get notificationsPrefsDescWallet;

  /// Description for account notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات الحساب والموافقة.'**
  String get notificationsPrefsDescAccount;

  /// Description for catalog notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات المنتجات والكتالوج.'**
  String get notificationsPrefsDescCatalog;

  /// Description for violations notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات المخالفات.'**
  String get notificationsPrefsDescViolations;

  /// Description for system notifications preferences
  ///
  /// In ar, this message translates to:
  /// **'إدارة إشعارات النظام والإعلانات.'**
  String get notificationsPrefsDescSystem;

  /// Push notifications channel label
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات المنبثقة'**
  String get notificationsChannelPush;

  /// Email notifications channel label
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get notificationsChannelEmail;

  /// SMS notifications channel label
  ///
  /// In ar, this message translates to:
  /// **'الرسائل النصية'**
  String get notificationsChannelSms;

  /// Push notifications channel description
  ///
  /// In ar, this message translates to:
  /// **'استلام إشعارات على الجهاز.'**
  String get notificationsChannelPushDesc;

  /// Email notifications channel description
  ///
  /// In ar, this message translates to:
  /// **'استلام تحديثات عبر البريد الإلكتروني.'**
  String get notificationsChannelEmailDesc;

  /// SMS notifications channel description
  ///
  /// In ar, this message translates to:
  /// **'استلام تنبيهات عبر الرسائل النصية.'**
  String get notificationsChannelSmsDesc;

  /// Notification action: track order
  ///
  /// In ar, this message translates to:
  /// **'تتبع الطلب'**
  String get notificationsActionTrackOrder;

  /// Notification action: shop now
  ///
  /// In ar, this message translates to:
  /// **'تسوق الآن'**
  String get notificationsActionShopNow;

  /// Notification action: receive points
  ///
  /// In ar, this message translates to:
  /// **'استلام النقاط'**
  String get notificationsActionReceivePoints;

  /// Notification action: chat now
  ///
  /// In ar, this message translates to:
  /// **'دردش الآن'**
  String get notificationsActionChatNow;

  /// Notification action: view details
  ///
  /// In ar, this message translates to:
  /// **'عرض التفاصيل'**
  String get notificationsActionViewDetails;

  /// Relative time label for now
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get notificationsTimeNow;

  /// Relative time label for minutes ago with count placeholder
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة'**
  String notificationsTimeMinutesAgo(String count);

  /// Relative time label for hours ago with count placeholder
  ///
  /// In ar, this message translates to:
  /// **'{count} ساعة'**
  String notificationsTimeHoursAgo(String count);

  /// Relative time label for yesterday (short form)
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get notificationsTimeYesterdayShort;

  /// Fallback title: order placed
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get notificationsFbTitleOrderPlaced;

  /// Fallback title: order confirmed
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الطلب'**
  String get notificationsFbTitleOrderConfirmed;

  /// Fallback title: order cancelled
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الطلب'**
  String get notificationsFbTitleOrderCancelled;

  /// Fallback title: order rejected
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب'**
  String get notificationsFbTitleOrderRejected;

  /// Fallback title: order on the way
  ///
  /// In ar, this message translates to:
  /// **'الطلب في الطريق'**
  String get notificationsFbTitleOrderOnTheWay;

  /// Fallback title: order delivered
  ///
  /// In ar, this message translates to:
  /// **'تم توصيل الطلب'**
  String get notificationsFbTitleOrderDelivered;

  /// Fallback title: delivery offered
  ///
  /// In ar, this message translates to:
  /// **'عرض توصيل جديد'**
  String get notificationsFbTitleDeliveryOffered;

  /// Fallback title: delivery assigned
  ///
  /// In ar, this message translates to:
  /// **'تم تخصيص طلب لك'**
  String get notificationsFbTitleDeliveryAssigned;

  /// Fallback title: delivery picked up
  ///
  /// In ar, this message translates to:
  /// **'تم استلام الطلب'**
  String get notificationsFbTitleDeliveryPickedUp;

  /// Fallback title: delivery completed
  ///
  /// In ar, this message translates to:
  /// **'تم إكمال التوصيل'**
  String get notificationsFbTitleDeliveryCompleted;

  /// Fallback title: wallet credited
  ///
  /// In ar, this message translates to:
  /// **'إيداع في المحفظة'**
  String get notificationsFbTitleWalletCredited;

  /// Fallback title: wallet debited
  ///
  /// In ar, this message translates to:
  /// **'خصم من المحفظة'**
  String get notificationsFbTitleWalletDebited;

  /// Fallback title: wallet payout processed
  ///
  /// In ar, this message translates to:
  /// **'تم معالجة الدفع'**
  String get notificationsFbTitleWalletPayoutProcessed;

  /// Fallback title: account approved
  ///
  /// In ar, this message translates to:
  /// **'تم قبول الحساب'**
  String get notificationsFbTitleAccountApproved;

  /// Fallback title: account rejected
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الحساب'**
  String get notificationsFbTitleAccountRejected;

  /// Fallback title: account suspended
  ///
  /// In ar, this message translates to:
  /// **'تم تعليق الحساب'**
  String get notificationsFbTitleAccountSuspended;

  /// Fallback title: catalog review approved
  ///
  /// In ar, this message translates to:
  /// **'تم قبول المنتج'**
  String get notificationsFbTitleCatalogReviewApproved;

  /// Fallback title: catalog review rejected
  ///
  /// In ar, this message translates to:
  /// **'تم رفض المنتج'**
  String get notificationsFbTitleCatalogReviewRejected;

  /// Fallback title: violation issued
  ///
  /// In ar, this message translates to:
  /// **'تم إصدار مخالفة'**
  String get notificationsFbTitleViolationIssued;

  /// Fallback title: violation status changed
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة المخالفة'**
  String get notificationsFbTitleViolationStatusChanged;

  /// Fallback title: system announcement
  ///
  /// In ar, this message translates to:
  /// **'إعلان عام'**
  String get notificationsFbTitleSystemAnnouncement;

  /// Fallback title: support chat message received
  ///
  /// In ar, this message translates to:
  /// **'رسالة جديدة'**
  String get notificationsFbTitleSupportChatMsgReceived;

  /// Fallback title: support ticket created
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء تذكرة دعم'**
  String get notificationsFbTitleSupportTicketCreated;

  /// Fallback title: support ticket status changed
  ///
  /// In ar, this message translates to:
  /// **'تحديث حالة التذكرة'**
  String get notificationsFbTitleSupportTicketStatusChanged;

  /// Fallback title: support ticket reply received
  ///
  /// In ar, this message translates to:
  /// **'رد جديد على التذكرة'**
  String get notificationsFbTitleSupportTicketReplyReceived;

  /// Fallback default title
  ///
  /// In ar, this message translates to:
  /// **'إشعار'**
  String get notificationsFbTitleDefault;

  /// Fallback body: order placed
  ///
  /// In ar, this message translates to:
  /// **'لديك طلب جديد، يرجى مراجعته في أقرب وقت.'**
  String get notificationsFbBodyOrderPlaced;

  /// Fallback body: order confirmed
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد طلبك بنجاح.'**
  String get notificationsFbBodyOrderConfirmed;

  /// Fallback body: order cancelled
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الطلب، لمزيد من التفاصيل تفضل بزيارة صفحة الطلبات.'**
  String get notificationsFbBodyOrderCancelled;

  /// Fallback body: order rejected
  ///
  /// In ar, this message translates to:
  /// **'تم رفض الطلب، لمزيد من التفاصيل راجع صفحة الطلبات.'**
  String get notificationsFbBodyOrderRejected;

  /// Fallback body: order on the way
  ///
  /// In ar, this message translates to:
  /// **'الطلب في الطريق إليك الآن.'**
  String get notificationsFbBodyOrderOnTheWay;

  /// Fallback body: order delivered
  ///
  /// In ar, this message translates to:
  /// **'تم توصيل الطلب بنجاح. نشكرك على تعاملكم معنا.'**
  String get notificationsFbBodyOrderDelivered;

  /// Fallback body: delivery offered
  ///
  /// In ar, this message translates to:
  /// **'يوجد عرض توصيل جديد متاح لك، اضغط للعرض.'**
  String get notificationsFbBodyDeliveryOffered;

  /// Fallback body: delivery assigned
  ///
  /// In ar, this message translates to:
  /// **'تم تخصيص طلب توصيل لك بنجاح.'**
  String get notificationsFbBodyDeliveryAssigned;

  /// Fallback body: delivery picked up
  ///
  /// In ar, this message translates to:
  /// **'تم استلام الطلب من المتجر بنجاح.'**
  String get notificationsFbBodyDeliveryPickedUp;

  /// Fallback body: delivery completed
  ///
  /// In ar, this message translates to:
  /// **'تهانينا! تم إكمال عملية التوصيل بنجاح.'**
  String get notificationsFbBodyDeliveryCompleted;

  /// Fallback body: wallet credited
  ///
  /// In ar, this message translates to:
  /// **'تم إيداع مبلغ في محفظتك بنجاح.'**
  String get notificationsFbBodyWalletCredited;

  /// Fallback body: wallet debited
  ///
  /// In ar, this message translates to:
  /// **'تم خصم مبلغ من محفظتك.'**
  String get notificationsFbBodyWalletDebited;

  /// Fallback body: wallet payout processed
  ///
  /// In ar, this message translates to:
  /// **'تم معالجة طلب السحب من المحفظة.'**
  String get notificationsFbBodyWalletPayoutProcessed;

  /// Fallback body: account approved
  ///
  /// In ar, this message translates to:
  /// **'مبروك! تم قبول حسابك كبائع. يمكنك الآن إضافة منتجاتك.'**
  String get notificationsFbBodyAccountApproved;

  /// Fallback body: account rejected
  ///
  /// In ar, this message translates to:
  /// **'عذراً، لم يتم قبول حسابك. راجع بياناتك ثم أعد الإرسال.'**
  String get notificationsFbBodyAccountRejected;

  /// Fallback body: account suspended
  ///
  /// In ar, this message translates to:
  /// **'تم تعليق حسابك مؤقتاً. راجع البريد الإلكتروني للتفاصيل.'**
  String get notificationsFbBodyAccountSuspended;

  /// Fallback body: catalog review approved
  ///
  /// In ar, this message translates to:
  /// **'تم قبول المنتج وأصبح متاحاً في الكتالوج.'**
  String get notificationsFbBodyCatalogReviewApproved;

  /// Fallback body: catalog review rejected
  ///
  /// In ar, this message translates to:
  /// **'لم يتم قبول المنتج. يرجى مراجعة أسباب الرفض.'**
  String get notificationsFbBodyCatalogReviewRejected;

  /// Fallback body: violation issued
  ///
  /// In ar, this message translates to:
  /// **'تم إصدار مخالفة جديدة على حسابك. اضغط للتفاصيل.'**
  String get notificationsFbBodyViolationIssued;

  /// Fallback body: violation status changed
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة المخالفة. اضغط لعرض التفاصيل.'**
  String get notificationsFbBodyViolationStatusChanged;

  /// Fallback body: system announcement
  ///
  /// In ar, this message translates to:
  /// **'لديك إعلان جديد من التطبيق، اضغط للمزيد من التفاصيل.'**
  String get notificationsFbBodySystemAnnouncement;

  /// Fallback body: support ticket created
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء تذكرتك بنجاح، سيتواصل معك فريق الدعم قريباً.'**
  String get notificationsFbBodySupportTicketCreated;

  /// Fallback body: support ticket status changed
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث حالة تذكرتك. اضغط للدردشة.'**
  String get notificationsFbBodySupportTicketStatusChanged;

  /// Fallback body: support ticket reply received
  ///
  /// In ar, this message translates to:
  /// **'لديك رد جديد على تذكرتك، اضغط للدردشة.'**
  String get notificationsFbBodySupportTicketReplyReceived;

  /// Fallback body: support chat message received
  ///
  /// In ar, this message translates to:
  /// **'لديك رسالة جديدة من فريق الدعم.'**
  String get notificationsFbBodySupportChatMsgReceived;

  /// Fallback default body
  ///
  /// In ar, this message translates to:
  /// **'لديك إشعار جديد، اضغط لعرض التفاصيل.'**
  String get notificationsFbBodyDefault;

  /// Metadata for attachmentLimitReached
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إرفاق حتى 5 صور لكل تذكرة.'**
  String get attachmentLimitReached;

  /// Metadata for attachmentOpenFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح هذا المرفق. يرجى المحاولة مرة أخرى.'**
  String get attachmentOpenFailed;

  /// Metadata for attachmentPickFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرفاق هذه الصورة. يرجى المحاولة مرة أخرى.'**
  String get attachmentPickFailed;

  /// Metadata for attachmentSourceCamera
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get attachmentSourceCamera;

  /// Metadata for attachmentSourceDocument
  ///
  /// In ar, this message translates to:
  /// **'اختيار مستند (PDF)'**
  String get attachmentSourceDocument;

  /// Metadata for attachmentSourceGallery
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get attachmentSourceGallery;

  /// Metadata for attachmentTooLarge
  ///
  /// In ar, this message translates to:
  /// **'هذه الصورة كبيرة جدًا. يرجى اختيار صورة أصغر من 8 ميجابايت.'**
  String get attachmentTooLarge;

  /// Metadata for attachmentUnsupportedFormat
  ///
  /// In ar, this message translates to:
  /// **'صيغة هذه الصورة غير مدعومة. يرجى اختيار صورة بصيغة JPEG أو PNG أو WEBP.'**
  String get attachmentUnsupportedFormat;

  /// Metadata for authPasswordPolicyError
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وأن تحتوي على حروف وأرقام.'**
  String get authPasswordPolicyError;

  /// Metadata for authTooManyAttemptsError
  ///
  /// In ar, this message translates to:
  /// **'تم تجاوز عدد المحاولات المسموح. يرجى الانتظار قليلًا ثم المحاولة مرة أخرى.'**
  String get authTooManyAttemptsError;

  /// Metadata for commonCancel
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonCancel;

  /// Metadata for commonConfirm
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get commonConfirm;

  /// Metadata for commonEmailAddressLabel
  ///
  /// In ar, this message translates to:
  /// **'البريد الالكتروني'**
  String get commonEmailAddressLabel;

  /// Metadata for commonEmailRequired
  ///
  /// In ar, this message translates to:
  /// **'البريد مطلوب'**
  String get commonEmailRequired;

  /// Metadata for commonEnterEmailHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الالكتروني الخاص بك هنا'**
  String get commonEnterEmailHint;

  /// Metadata for commonEnterPasswordHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور ألخاصه بك  هنا'**
  String get commonEnterPasswordHint;

  /// زر إخفاء كلمة المرور
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كلمة المرور'**
  String get commonHidePassword;

  /// Metadata for commonInvalidEmail
  ///
  /// In ar, this message translates to:
  /// **'من فضلك ضع بريد صالح'**
  String get commonInvalidEmail;

  /// Metadata for commonMore
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get commonMore;

  /// Metadata for commonOrderDetails
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get commonOrderDetails;

  /// Metadata for commonPasswordLabel
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get commonPasswordLabel;

  /// Metadata for commonPasswordMinLength
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يقل طول كلمة المرور عن 6 أحرف'**
  String get commonPasswordMinLength;

  /// Metadata for commonPasswordRequired
  ///
  /// In ar, this message translates to:
  /// **'كلمه السر مطلوبة'**
  String get commonPasswordRequired;

  /// زر إظهار كلمة المرور
  ///
  /// In ar, this message translates to:
  /// **'إظهار كلمة المرور'**
  String get commonShowPassword;

  /// Metadata for createPasswordSubtitle
  ///
  /// In ar, this message translates to:
  /// **'يرجي إضافة كلمة مرور قوية للحفاظ علي بياناتك'**
  String get createPasswordSubtitle;

  /// Metadata for createPasswordTitle
  ///
  /// In ar, this message translates to:
  /// **'انشاء كلمة مرور جديدة'**
  String get createPasswordTitle;

  /// Metadata for faqContactSupportCta
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم'**
  String get faqContactSupportCta;

  /// Metadata for faqEmptyMessage
  ///
  /// In ar, this message translates to:
  /// **'لم يتم نشر أي أسئلة شائعة بعد. يرجى المحاولة لاحقًا.'**
  String get faqEmptyMessage;

  /// Metadata for faqEmptyTitle
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسئلة بعد'**
  String get faqEmptyTitle;

  /// Metadata for faqLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الأسئلة الشائعة. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get faqLoadErrorMessage;

  /// Metadata for faqLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الأسئلة الشائعة'**
  String get faqLoadErrorTitle;

  /// Metadata for faqNoResultsMessage
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسئلة مطابقة لبحثك.'**
  String get faqNoResultsMessage;

  /// Metadata for faqSearchHint
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سؤالك..'**
  String get faqSearchHint;

  /// Metadata for faqServerErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get faqServerErrorMessage;

  /// Metadata for faqSubtitle
  ///
  /// In ar, this message translates to:
  /// **'تعرف على كل ما يخص ناو دليفري'**
  String get faqSubtitle;

  /// Metadata for faqTitle
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة الشائعة'**
  String get faqTitle;

  /// Metadata for forgotPasswordRequestError
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رمز إعادة التعيين باستخدام البريد الإلكتروني المدخل.'**
  String get forgotPasswordRequestError;

  /// Metadata for forgotPasswordRequestOtp
  ///
  /// In ar, this message translates to:
  /// **'طلب OTP'**
  String get forgotPasswordRequestOtp;

  /// Metadata for forgotPasswordSubtitle
  ///
  /// In ar, this message translates to:
  /// **'سوف يتم ارسال التحقق التفعيل على بريدك الالكتروني'**
  String get forgotPasswordSubtitle;

  /// Metadata for forgotPasswordTitle
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور'**
  String get forgotPasswordTitle;

  /// Metadata for helpCenterTitle
  ///
  /// In ar, this message translates to:
  /// **'مركز المساعدة'**
  String get helpCenterTitle;

  /// Metadata for helpHeroSubtitle
  ///
  /// In ar, this message translates to:
  /// **'لم تجد الإجابة التي كنت تبحث عنها؟ اتصل بمركز الدعم لدينا!'**
  String get helpHeroSubtitle;

  /// Metadata for helpHeroTitle
  ///
  /// In ar, this message translates to:
  /// **'كيف يمكننا المساعدة؟'**
  String get helpHeroTitle;

  /// Metadata for helpSupportTicketsDesc
  ///
  /// In ar, this message translates to:
  /// **'تابع شكاويك واستفساراتك مع فريق الدعم'**
  String get helpSupportTicketsDesc;

  /// Metadata for helpSupportTicketsTitle
  ///
  /// In ar, this message translates to:
  /// **'تذكرة الدعم الفني'**
  String get helpSupportTicketsTitle;

  /// Metadata for helpWriteMessageHint
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالتك هنا..'**
  String get helpWriteMessageHint;

  /// Metadata for invalidVerificationCode
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غير صحيح أو انتهت صلاحيته.'**
  String get invalidVerificationCode;

  /// Metadata for languageTitle
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageTitle;

  /// Metadata for legalContentEmptyMessage
  ///
  /// In ar, this message translates to:
  /// **'لم يتم نشر هذا المستند بعد. يرجى المحاولة لاحقًا.'**
  String get legalContentEmptyMessage;

  /// Metadata for legalContentEmptyTitle
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محتوى بعد'**
  String get legalContentEmptyTitle;

  /// No description provided for @legalContentLastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {date}'**
  String legalContentLastUpdated(String date);

  /// Metadata for legalContentLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل هذا المستند. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get legalContentLoadErrorMessage;

  /// Metadata for legalContentLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المستند'**
  String get legalContentLoadErrorTitle;

  /// Metadata for legalContentServerErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get legalContentServerErrorMessage;

  /// Metadata for loginButton
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// Metadata for loginForgotPassword
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get loginForgotPassword;

  /// Metadata for loginInvalidCredentials
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غير صحيحة أو أن هذا الحساب ليس حساب مورد.'**
  String get loginInvalidCredentials;

  /// Metadata for loginNetworkError
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم. حاول مرة أخرى.'**
  String get loginNetworkError;

  /// Metadata for loginSubtitle
  ///
  /// In ar, this message translates to:
  /// **'يرجى تسجيل الدخول لتفعيل حالة الاتصال، وبدء استقبال الطلبات'**
  String get loginSubtitle;

  /// Metadata for loginSuspendedError
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حساب المورد هذا.'**
  String get loginSuspendedError;

  /// Metadata for loginTitle
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// Metadata for loginUnexpectedError
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تسجيل الدخول. حاول مرة أخرى.'**
  String get loginUnexpectedError;

  /// Metadata for loginVendorOnlyError
  ///
  /// In ar, this message translates to:
  /// **'يسمح هذا التطبيق بتسجيل دخول الموردين فقط.'**
  String get loginVendorOnlyError;

  /// Metadata for moreHelpCenterSubtitle
  ///
  /// In ar, this message translates to:
  /// **'تذاكر الدعم، سياسة الخصوصية - الشروط والأحكام'**
  String get moreHelpCenterSubtitle;

  /// Metadata for moreLanguageSubtitle
  ///
  /// In ar, this message translates to:
  /// **'التحكم في لغه التطبيق'**
  String get moreLanguageSubtitle;

  /// Metadata for moreLogout
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج '**
  String get moreLogout;

  /// Metadata for moreLogoutConfirmMessage
  ///
  /// In ar, this message translates to:
  /// **'سوف يتطلب منك إدخال معلومات تسجيل الدخول مرة أخرى.'**
  String get moreLogoutConfirmMessage;

  /// Metadata for moreLogoutConfirmTitle
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج؟'**
  String get moreLogoutConfirmTitle;

  /// Metadata for moreLogoutFailedMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم لتسجيل الخروج، لكن تم تسجيل خروجك من هذا الجهاز.'**
  String get moreLogoutFailedMessage;

  /// Metadata for moreLogoutSubtitle
  ///
  /// In ar, this message translates to:
  /// **'سوف يتطلب منك تسجيل معلومات الدخول مرة أخري'**
  String get moreLogoutSubtitle;

  /// Metadata for moreProfileSubtitle
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات - الدخول وكلمة السر'**
  String get moreProfileSubtitle;

  /// Metadata for moreProfileTitle
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get moreProfileTitle;

  /// Metadata for moreSuggestionsSubtitle
  ///
  /// In ar, this message translates to:
  /// **' شاركنا أفكارك وساعد في تطوير مجتمع ناو دليفري'**
  String get moreSuggestionsSubtitle;

  /// Metadata for navProducts
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get navProducts;

  /// Metadata for navRequests
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get navRequests;

  /// Metadata for notificationsFieldSubCategory
  ///
  /// In ar, this message translates to:
  /// **'الفئة الفرعية'**
  String get notificationsFieldSubCategory;

  /// Metadata for notificationsFieldCategory
  ///
  /// In ar, this message translates to:
  /// **'الفئة'**
  String get notificationsFieldCategory;

  /// Metadata for notificationsFieldProduct
  ///
  /// In ar, this message translates to:
  /// **'المنتج'**
  String get notificationsFieldProduct;

  /// Metadata for notificationsFieldSku
  ///
  /// In ar, this message translates to:
  /// **'كود المنتج'**
  String get notificationsFieldSku;

  /// Metadata for notificationsFieldName
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get notificationsFieldName;

  /// Metadata for notificationsTitle
  ///
  /// In ar, this message translates to:
  /// **'الاشعارات'**
  String get notificationsTitle;

  /// Metadata for notificationsToday
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get notificationsToday;

  /// Metadata for notificationsYesterday
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get notificationsYesterday;

  /// Metadata for orderActionErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما. يرجى المحاولة مرة أخرى.'**
  String get orderActionErrorMessage;

  /// Metadata for orderActionErrorMessageNetwork
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get orderActionErrorMessageNetwork;

  /// Metadata for orderApprove
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get orderApprove;

  /// Metadata for orderCountdownLabel
  ///
  /// In ar, this message translates to:
  /// **'الوقت المتبقي لتاكيد الطلب'**
  String get orderCountdownLabel;

  /// Metadata for orderCustomerComment
  ///
  /// In ar, this message translates to:
  /// **'تعليق العميل'**
  String get orderCustomerComment;

  /// Metadata for orderIsReady
  ///
  /// In ar, this message translates to:
  /// **'الطلب جاهز، المندوب في الطريق إليك الاستلام الطلب'**
  String get orderIsReady;

  /// Metadata for orderLocationLabel
  ///
  /// In ar, this message translates to:
  /// **'الموقع :'**
  String get orderLocationLabel;

  /// Metadata for orderNumberLabel
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب :'**
  String get orderNumberLabel;

  /// No description provided for @orderQuantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية: {count}'**
  String orderQuantityLabel(String count);

  /// Metadata for orderReadyForDelivery
  ///
  /// In ar, this message translates to:
  /// **'جاهز للتسليم'**
  String get orderReadyForDelivery;

  /// Metadata for orderReject
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get orderReject;

  /// Metadata for orderStatusCancelled
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get orderStatusCancelled;

  /// Metadata for orderStatusCompleted
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get orderStatusCompleted;

  /// Metadata for orderStatusDelivery
  ///
  /// In ar, this message translates to:
  /// **'جاري التوصيل'**
  String get orderStatusDelivery;

  /// Metadata for orderStatusRejected
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orderStatusRejected;

  /// Metadata for orderStatusReturned
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get orderStatusReturned;

  /// Metadata for orderSummaryDelivery
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get orderSummaryDelivery;

  /// Metadata for orderSummarySubtotal
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get orderSummarySubtotal;

  /// Metadata for orderSummaryTitle
  ///
  /// In ar, this message translates to:
  /// **'ملخص الطلب'**
  String get orderSummaryTitle;

  /// Metadata for orderSummaryTotal
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلب :'**
  String get orderSummaryTotal;

  /// Metadata for orderSummaryVat
  ///
  /// In ar, this message translates to:
  /// **'إجمالي ضريبة القيمة المضافة.'**
  String get orderSummaryVat;

  /// Metadata for orderTimelineStatusAccepted
  ///
  /// In ar, this message translates to:
  /// **'تم القبول'**
  String get orderTimelineStatusAccepted;

  /// Metadata for orderTimelineStatusCancelled
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get orderTimelineStatusCancelled;

  /// Metadata for orderTimelineStatusDelivered
  ///
  /// In ar, this message translates to:
  /// **'تم التوصيل'**
  String get orderTimelineStatusDelivered;

  /// Metadata for orderTimelineStatusOnTheWay
  ///
  /// In ar, this message translates to:
  /// **'في الطريق للتوصيل'**
  String get orderTimelineStatusOnTheWay;

  /// Metadata for orderTimelineStatusPending
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الطلب'**
  String get orderTimelineStatusPending;

  /// Metadata for orderTimelineStatusPreparing
  ///
  /// In ar, this message translates to:
  /// **'قيد التحضير'**
  String get orderTimelineStatusPreparing;

  /// Metadata for orderTimelineStatusReady
  ///
  /// In ar, this message translates to:
  /// **'جاهز للاستلام'**
  String get orderTimelineStatusReady;

  /// Metadata for orderTimelineStatusRejected
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orderTimelineStatusRejected;

  /// Metadata for orderTotalLabel
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلب :'**
  String get orderTotalLabel;

  /// Metadata for orderTracking
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get orderTracking;

  /// Metadata for orderWaitingCourier
  ///
  /// In ar, this message translates to:
  /// **'بانتظار وصول المندوب...'**
  String get orderWaitingCourier;

  /// Metadata for ordersEmptyInPreparation
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات قيد التجهيز'**
  String get ordersEmptyInPreparation;

  /// Metadata for ordersEmptyLog
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات في السجل'**
  String get ordersEmptyLog;

  /// Metadata for ordersEmptyNew
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات حاليا'**
  String get ordersEmptyNew;

  /// Metadata for ordersLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طلباتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.'**
  String get ordersLoadErrorMessage;

  /// Metadata for ordersLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات'**
  String get ordersLoadErrorTitle;

  /// Metadata for ordersTabInPreparation
  ///
  /// In ar, this message translates to:
  /// **'قيد التجهيز'**
  String get ordersTabInPreparation;

  /// Metadata for ordersTabLog
  ///
  /// In ar, this message translates to:
  /// **'سجل الطلبات'**
  String get ordersTabLog;

  /// Metadata for ordersTabNew
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الجديدة'**
  String get ordersTabNew;

  /// Metadata for passwordHintConfirm
  ///
  /// In ar, this message translates to:
  /// **'ادخل تاكيد كلمه المرور هنا'**
  String get passwordHintConfirm;

  /// Metadata for passwordLabelConfirm
  ///
  /// In ar, this message translates to:
  /// **'تاكيد كلمة المرور'**
  String get passwordLabelConfirm;

  /// Metadata for passwordMismatch
  ///
  /// In ar, this message translates to:
  /// **'تاكيد كلمة المرور غير متطابقة مع كلمة المرور'**
  String get passwordMismatch;

  /// Metadata for passwordRuleCase
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على حروف كبيرة وصغيرة'**
  String get passwordRuleCase;

  /// Metadata for passwordRuleMatch
  ///
  /// In ar, this message translates to:
  /// **'كلمتي المرور متطابقتين'**
  String get passwordRuleMatch;

  /// Metadata for passwordRuleMinChars
  ///
  /// In ar, this message translates to:
  /// **'8 حروف علي الاقل'**
  String get passwordRuleMinChars;

  /// Metadata for passwordRuleNumber
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على رقم واحد على الأقل'**
  String get passwordRuleNumber;

  /// Metadata for privacyPolicyDesc
  ///
  /// In ar, this message translates to:
  /// **'كيف نحمي ونعالج بياناتك الشخصية'**
  String get privacyPolicyDesc;

  /// Metadata for privacyPolicyTitle
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicyTitle;

  /// Metadata for productAvailabilityConflictError
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث هذا المنتج من مكان آخر، جاري تحديث القائمة...'**
  String get productAvailabilityConflictError;

  /// Metadata for productAvailabilityUpdateError
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث حالة التوفر، يرجى المحاولة مرة أخرى.'**
  String get productAvailabilityUpdateError;

  /// Metadata for productAvailable
  ///
  /// In ar, this message translates to:
  /// **'متوفر'**
  String get productAvailable;

  /// Metadata for productNotAvailable
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get productNotAvailable;

  /// Metadata for productOutOfStockCannotEnable
  ///
  /// In ar, this message translates to:
  /// **'هذا المنتج نفذ من المخزون ولا يمكن جعله متوفراً، يرجى إعادة تخزينه أولاً.'**
  String get productOutOfStockCannotEnable;

  /// Metadata for productsEmptyMessage
  ///
  /// In ar, this message translates to:
  /// **'عذراً، لم يتم العثور على الكلمة التي أدخلتها، يرجى التحقق مرة أخرى أو البحث باستخدام كلمة رئيسية أخرى.'**
  String get productsEmptyMessage;

  /// Metadata for productsEmptyTitle
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على اي منتج'**
  String get productsEmptyTitle;

  /// Metadata for productsLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل منتجاتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.'**
  String get productsLoadErrorMessage;

  /// Metadata for productsLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المنتجات'**
  String get productsLoadErrorTitle;

  /// Metadata for productsManagementTitle
  ///
  /// In ar, this message translates to:
  /// **'أدارة المنتجات'**
  String get productsManagementTitle;

  /// رسالة تظهر عند تحميل جزء فقط من قائمة المنتجات
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بعض المنتجات. يتم عرض النتائج المتاحة حالياً.'**
  String get productsPartialLoadMessage;

  /// Metadata for productsSearchHint
  ///
  /// In ar, this message translates to:
  /// **'البحث عن منتج..'**
  String get productsSearchHint;

  /// اسم افتراضي للمنتج عند غياب الاسم المترجم
  ///
  /// In ar, this message translates to:
  /// **'منتج بدون اسم'**
  String get productsUnnamedProduct;

  /// وصف وصول لإجراء تغيير الصورة الشخصية
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get profileChangePhoto;

  /// Metadata for profileCityFallback
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get profileCityFallback;

  /// Metadata for profileCityLabel
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get profileCityLabel;

  /// Metadata for profileCountryLabel
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get profileCountryLabel;

  /// Metadata for profileCountrySaudiArabia
  ///
  /// In ar, this message translates to:
  /// **'المملكة العربية السعودية'**
  String get profileCountrySaudiArabia;

  /// Metadata for profileDiscardButton
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get profileDiscardButton;

  /// Metadata for profileDiscardChangesMessage
  ///
  /// In ar, this message translates to:
  /// **'لديك تغييرات غير محفوظة سيتم فقدانها.'**
  String get profileDiscardChangesMessage;

  /// Metadata for profileDiscardChangesTitle
  ///
  /// In ar, this message translates to:
  /// **'تجاهل التغييرات؟'**
  String get profileDiscardChangesTitle;

  /// Metadata for profileEditTitle
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get profileEditTitle;

  /// Metadata for profileEmailLabel
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get profileEmailLabel;

  /// Metadata for profileLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بياناتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get profileLoadErrorMessage;

  /// Metadata for profileLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الملف الشخصي'**
  String get profileLoadErrorTitle;

  /// Metadata for profilePhoneLabel
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get profilePhoneLabel;

  /// Metadata for profilePhotoSourceCamera
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get profilePhotoSourceCamera;

  /// Metadata for profilePhotoSourceGallery
  ///
  /// In ar, this message translates to:
  /// **'اختر من المعرض'**
  String get profilePhotoSourceGallery;

  /// Metadata for profilePhotoUpdateFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الصورة الشخصية. يرجى المحاولة مرة أخرى.'**
  String get profilePhotoUpdateFailed;

  /// Metadata for profilePhotoUpdateFailedNetwork
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get profilePhotoUpdateFailedNetwork;

  /// Metadata for profileSaveButton
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get profileSaveButton;

  /// Metadata for profileSaveFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ التعديلات. يرجى المحاولة مرة أخرى.'**
  String get profileSaveFailed;

  /// Metadata for profileSaveFailedNetwork
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get profileSaveFailedNetwork;

  /// Metadata for profileSaveSuccess
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات بنجاح.'**
  String get profileSaveSuccess;

  /// Metadata for profileServerErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get profileServerErrorMessage;

  /// Metadata for profileUsernameLabel
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get profileUsernameLabel;

  /// Metadata for profileUsernameEnglishLabel
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم (بالإنجليزية)'**
  String get profileUsernameEnglishLabel;

  /// Metadata for profileUsernameArabicLabel
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم (بالعربية)'**
  String get profileUsernameArabicLabel;

  /// Metadata for requestDeniedConfirm
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get requestDeniedConfirm;

  /// Metadata for requestDeniedReasonHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل سبب الفرفض الخاص بك هنا بالتفصيل..'**
  String get requestDeniedReasonHint;

  /// Metadata for requestDeniedReasonTitle
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get requestDeniedReasonTitle;

  /// Metadata for requestDeniedReversal
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get requestDeniedReversal;

  /// Metadata for requestDeniedTitle
  ///
  /// In ar, this message translates to:
  /// **'رفض الطلب'**
  String get requestDeniedTitle;

  /// Metadata for requestDeniedWarningBody
  ///
  /// In ar, this message translates to:
  /// **' رفض الطلبات دون سبب هام جداً يخالف شروط الاستخدام و رفض طلبات الشراء المتكررة تعرض حسابك للحظر بالاضافة لخفض تقييم المتجر.'**
  String get requestDeniedWarningBody;

  /// Metadata for requestDeniedWarningPrefix
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: '**
  String get requestDeniedWarningPrefix;

  /// Metadata for retryButtonLabel
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryButtonLabel;

  /// Metadata for searchResultsFound
  ///
  /// In ar, this message translates to:
  /// **' تم العثور '**
  String get searchResultsFound;

  /// Metadata for searchResultsOf
  ///
  /// In ar, this message translates to:
  /// **'نتائج'**
  String get searchResultsOf;

  /// Metadata for settingsLanguageArabic
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// Metadata for settingsLanguageEnglish
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Metadata for splashVendorLabel
  ///
  /// In ar, this message translates to:
  /// **'البائع'**
  String get splashVendorLabel;

  /// Metadata for storeClosedBody
  ///
  /// In ar, this message translates to:
  /// **'لن تتمكن من استقبال أي طلبات جديدة من العملاء طالما أن حالة المتجر \"مغلق\". يرجى تفعيل زر \"حالة المتجر\" في الأعلى لتبدأ في استقبال الطلبات فوراً.'**
  String get storeClosedBody;

  /// Metadata for storeClosedTitle
  ///
  /// In ar, this message translates to:
  /// **'متجرك مغلق حالياً '**
  String get storeClosedTitle;

  /// No description provided for @storeCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود المتجر : {code}'**
  String storeCodeLabel(String code);

  /// Metadata for storeStatusActive
  ///
  /// In ar, this message translates to:
  /// **'فعال'**
  String get storeStatusActive;

  /// Metadata for storeStatusClosed
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get storeStatusClosed;

  /// Metadata for storeStatusTitle
  ///
  /// In ar, this message translates to:
  /// **'حالة المتجر'**
  String get storeStatusTitle;

  /// Metadata for submissionDateLabel
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإرسال'**
  String get submissionDateLabel;

  /// Heading above the details card on the submission details screen
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get submissionDetailsSectionTitle;

  /// Metadata for submissionDetailsTitle
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get submissionDetailsTitle;

  /// Metadata for submissionMessageLabel
  ///
  /// In ar, this message translates to:
  /// **'رسالتك'**
  String get submissionMessageLabel;

  /// Metadata for submissionNoReplyYet
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رد بعد — سنرد هنا فور توفره.'**
  String get submissionNoReplyYet;

  /// Metadata for submissionReferenceLabel
  ///
  /// In ar, this message translates to:
  /// **'الرقم المرجعي'**
  String get submissionReferenceLabel;

  /// Metadata for submissionReplyLabel
  ///
  /// In ar, this message translates to:
  /// **'رد الدعم'**
  String get submissionReplyLabel;

  /// Metadata for submissionStatusInReview
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get submissionStatusInReview;

  /// Metadata for submissionStatusLabel
  ///
  /// In ar, this message translates to:
  /// **'حالة الطلب'**
  String get submissionStatusLabel;

  /// Metadata for submissionStatusNew
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get submissionStatusNew;

  /// Metadata for submissionStatusResolved
  ///
  /// In ar, this message translates to:
  /// **'تم الحل'**
  String get submissionStatusResolved;

  /// Metadata for submissionTypeLabel
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get submissionTypeLabel;

  /// Metadata for submissionsEmpty
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بإرسال أي شيء بعد.'**
  String get submissionsEmpty;

  /// Metadata for submissionsLoadErrorMessage
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طلباتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get submissionsLoadErrorMessage;

  /// Metadata for submissionsLoadErrorTitle
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات'**
  String get submissionsLoadErrorTitle;

  /// رسالة تظهر عند فشل تحميل المزيد في صفحة الطلبات
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المزيد من الطلبات. يرجى المحاولة مرة أخرى.'**
  String get submissionsLoadMoreFailedMessage;

  /// Footer button on the submissions list that opens the submission form
  ///
  /// In ar, this message translates to:
  /// **'تقديم اقتراح او شكوي'**
  String get submissionsSubmitNewCta;

  /// Metadata for suggestionTypeComplaint
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get suggestionTypeComplaint;

  /// Metadata for suggestionTypeSuggestion
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get suggestionTypeSuggestion;

  /// Metadata for suggestionsInvalidSaudiMobile
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم جوال سعودي صحيح يبدأ بـ 05 ويتكون من 10 أرقام.'**
  String get suggestionsInvalidSaudiMobile;

  /// Metadata for suggestionsMessageHint
  ///
  /// In ar, this message translates to:
  /// **'اكتب مقترحك أو مرئياتك الخاص بك هنا'**
  String get suggestionsMessageHint;

  /// Metadata for suggestionsMobileHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الجوال الخاص بك هنا'**
  String get suggestionsMobileHint;

  /// Metadata for suggestionsMobileLabel
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get suggestionsMobileLabel;

  /// Metadata for suggestionsNameHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الكريم الخاص بك هنا'**
  String get suggestionsNameHint;

  /// Metadata for suggestionsNameLabel
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get suggestionsNameLabel;

  /// Metadata for suggestionsSubmit
  ///
  /// In ar, this message translates to:
  /// **'تقديم الاقتراح'**
  String get suggestionsSubmit;

  /// Metadata for suggestionsSubmitFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.'**
  String get suggestionsSubmitFailed;

  /// Metadata for suggestionsSubmitFailedNetwork
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get suggestionsSubmitFailedNetwork;

  /// Metadata for suggestionsSubmitSuccess
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالتك بنجاح.'**
  String get suggestionsSubmitSuccess;

  /// Metadata for suggestionsTitle
  ///
  /// In ar, this message translates to:
  /// **'المقترحات والشكاوى'**
  String get suggestionsTitle;

  /// Metadata for supportTicketsEmpty
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بفتح أي تذاكر دعم حتى الآن.'**
  String get supportTicketsEmpty;

  /// Metadata for supportTicketsLoadFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل تذاكر الدعم. يرجى المحاولة مرة أخرى.'**
  String get supportTicketsLoadFailed;

  /// Metadata for supportTicketsNoResults
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تذاكر مطابقة لبحثك أو الفلتر المحدد.'**
  String get supportTicketsNoResults;

  /// Tooltip for opening a support ticket attachment
  ///
  /// In ar, this message translates to:
  /// **'فتح المرفق'**
  String get supportTicketsOpenAttachmentTooltip;

  /// Tooltip for removing a pending support ticket attachment
  ///
  /// In ar, this message translates to:
  /// **'إزالة المرفق'**
  String get supportTicketsRemoveAttachmentTooltip;

  /// Metadata for supportTicketsSearchHint
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم التذكرة أو العنوان'**
  String get supportTicketsSearchHint;

  /// Tooltip for the support ticket send button
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرسالة'**
  String get supportTicketsSendButtonTooltip;

  /// Metadata for supportTicketsSendFailed
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.'**
  String get supportTicketsSendFailed;

  /// Metadata for termsConditionsDesc
  ///
  /// In ar, this message translates to:
  /// **'قواعد وضوابط استخدام تطبيق NOW'**
  String get termsConditionsDesc;

  /// Metadata for termsConditionsTitle
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsConditionsTitle;

  /// Metadata for ticketAttachmentsFormatsNote
  ///
  /// In ar, this message translates to:
  /// **'صيغ الصور المدعومة: JPEG, PNG, JPG, WEBP\n(الحد الأقصى للحجم 8 ميجابايت للصور، 15 ميجابايت لملفات PDF)'**
  String get ticketAttachmentsFormatsNote;

  /// Metadata for ticketAttachmentsLabel
  ///
  /// In ar, this message translates to:
  /// **'المرفقات وإثبات المشكلة'**
  String get ticketAttachmentsLabel;

  /// Metadata for ticketAttachmentsUploadCta
  ///
  /// In ar, this message translates to:
  /// **'انقر للتحميل'**
  String get ticketAttachmentsUploadCta;

  /// Metadata for ticketCategoryBranchesInventory
  ///
  /// In ar, this message translates to:
  /// **'الفروع والمخزون'**
  String get ticketCategoryBranchesInventory;

  /// Metadata for ticketCategoryFinancial
  ///
  /// In ar, this message translates to:
  /// **'مالي'**
  String get ticketCategoryFinancial;

  /// Metadata for ticketCategoryHint
  ///
  /// In ar, this message translates to:
  /// **'اختر نوع القسم / التصنيف الخاص بك هنا'**
  String get ticketCategoryHint;

  /// Metadata for ticketCategoryLabel
  ///
  /// In ar, this message translates to:
  /// **'نوع القسم / التصنيف'**
  String get ticketCategoryLabel;

  /// Metadata for ticketCategoryOrdersAndBanners
  ///
  /// In ar, this message translates to:
  /// **'الطلبات والبانرات'**
  String get ticketCategoryOrdersAndBanners;

  /// Metadata for ticketCategoryOther
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get ticketCategoryOther;

  /// Metadata for ticketCategoryTechnical
  ///
  /// In ar, this message translates to:
  /// **'فني'**
  String get ticketCategoryTechnical;

  /// Metadata for ticketClosedNotice
  ///
  /// In ar, this message translates to:
  /// **'هذه التذكرة مغلقة ولا يمكن إرسال المزيد من الردود عليها.'**
  String get ticketClosedNotice;

  /// Metadata for ticketCreateNew
  ///
  /// In ar, this message translates to:
  /// **'فتح تذكرة جديده'**
  String get ticketCreateNew;

  /// Metadata for ticketCreateSubmit
  ///
  /// In ar, this message translates to:
  /// **'إنشاء تذكرة جديدة'**
  String get ticketCreateSubmit;

  /// Metadata for ticketDescriptionHint
  ///
  /// In ar, this message translates to:
  /// **'اكتب شرح المشكلة الخاص بك هنا'**
  String get ticketDescriptionHint;

  /// Metadata for ticketDescriptionLabel
  ///
  /// In ar, this message translates to:
  /// **'شرح المشكلة'**
  String get ticketDescriptionLabel;

  /// No description provided for @ticketNumber.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة رقم {number}#'**
  String ticketNumber(String number);

  /// Metadata for ticketStatusClosed
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get ticketStatusClosed;

  /// Metadata for ticketStatusFilterAll
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get ticketStatusFilterAll;

  /// Metadata for ticketStatusPending
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get ticketStatusPending;

  /// Metadata for ticketStatusProcessing
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get ticketStatusProcessing;

  /// Metadata for ticketStatusUnderReview
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get ticketStatusUnderReview;

  /// Metadata for ticketTitleHint
  ///
  /// In ar, this message translates to:
  /// **'أدخل عنوان المشكلة الخاص بك هنا'**
  String get ticketTitleHint;

  /// Metadata for ticketTitleLabel
  ///
  /// In ar, this message translates to:
  /// **'عنوان المشكلة'**
  String get ticketTitleLabel;

  /// Metadata for verificationChangeEmail
  ///
  /// In ar, this message translates to:
  /// **'تغير بريدك الالكتروني'**
  String get verificationChangeEmail;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In ar, this message translates to:
  /// **'تم ارسال رمز  مكون من 5 أرقام على بريدك الالكتروني\n({email})، '**
  String verificationCodeSentTo(String email);

  /// Metadata for verificationPasteCode
  ///
  /// In ar, this message translates to:
  /// **'لصق الرمز'**
  String get verificationPasteCode;

  /// Metadata for verificationResendIn
  ///
  /// In ar, this message translates to:
  /// **' اعادة الارسال'**
  String get verificationResendIn;

  /// Metadata for verificationResendQuestion
  ///
  /// In ar, this message translates to:
  /// **'لم أتلق الرمز'**
  String get verificationResendQuestion;

  /// Metadata for verificationTitle
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق'**
  String get verificationTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
