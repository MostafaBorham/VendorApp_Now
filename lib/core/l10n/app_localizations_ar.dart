// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get notificationsNavWallet =>
      'سيتم توجيهك إلى المزيد… (الإشعارات المالية)';

  @override
  String get notificationsNavCatalog => 'سيتم توجيهك إلى الكتالوج…';

  @override
  String get notificationsNavViolations => 'سيتم توجيهك إلى قسم المخالفات…';

  @override
  String notificationsSystemAnnouncement(String title) {
    return 'إشعار عام: $title';
  }

  @override
  String get notificationsNoDetailsPage =>
      'لا توجد صفحة تفاصيل متاحة لهذا النوع من الإشعارات حالياً.';

  @override
  String get notificationsDeleteTitle => 'حذف الإشعار';

  @override
  String get notificationsDeleteMessage =>
      'هل تريد بالتأكيد حذف هذا الإشعار؟ لا يمكن التراجع عن هذه العملية.';

  @override
  String get notificationsDeleteConfirm => 'حذف';

  @override
  String get notificationsMarkAllTitle => 'تعليم الكل كمقروء';

  @override
  String notificationsMarkAllMessage(String count) {
    return 'سيتم تعليم $count إشعار كمقروء. هل تريد المتابعة؟';
  }

  @override
  String get notificationsMarkAllConfirm => 'تعليم الكل';

  @override
  String get notificationsOpLoadMoreFailed => 'تعذر تحميل المزيد من الإشعارات.';

  @override
  String get notificationsOpMarkReadFailed => 'تعذر تعليم الإشعار كمقروء.';

  @override
  String get notificationsOpMarkAllFailed => 'تعذر تعليم الإشعارات كمقروءة.';

  @override
  String get notificationsOpDeleteFailed => 'تعذر حذف الإشعار.';

  @override
  String get notificationsSnackDeleted => 'تم حذف الإشعار.';

  @override
  String get notificationsSnackAllMarked => 'تم تعليم الإشعارات كمقروءة.';

  @override
  String get notificationsAppBarReadAll => 'قراءة الكل';

  @override
  String get notificationsFilterAll => 'الكل';

  @override
  String get notificationsFilterUnread => 'غير المقروءة';

  @override
  String get notificationsFilterRead => 'المقروءة';

  @override
  String get notificationsCategoryAll => 'جميع الفئات';

  @override
  String get notificationsCategoryOrders => 'الطلبات';

  @override
  String get notificationsCategoryWallet => 'المحفظة';

  @override
  String get notificationsCategoryAccount => 'الحساب';

  @override
  String get notificationsCategoryCatalog => 'الكتالوج';

  @override
  String get notificationsCategoryViolations => 'المخالفات';

  @override
  String get notificationsCategorySystem => 'النظام';

  @override
  String get notificationsErrorNetwork =>
      'تعذر الاتصال بالإنترنت. برجاء التحقق من اتصالك ثم المحاولة مرة أخرى.';

  @override
  String get notificationsErrorLoad =>
      'تعذر تحميل الإشعارات. برجاء المحاولة مرة أخرى.';

  @override
  String get notificationsEmptyTitle => 'لا توجد إشعارات';

  @override
  String get notificationsEmptySubtitle => 'ستظهر إشعاراتك هنا عند وصولها.';

  @override
  String get notificationsPrefsTitle => 'إعدادات الإشعارات';

  @override
  String get notificationsPrefsSaveFailed => 'تعذر حفظ الإعدادات.';

  @override
  String get notificationsPrefsLoadFailed => 'تعذر تحميل إعدادات الإشعارات.';

  @override
  String get notificationsPrefsEmptyTitle => 'لا توجد إعدادات';

  @override
  String get notificationsPrefsEmptyMsg =>
      'لا توجد إعدادات إشعارات متاحة حالياً.';

  @override
  String get notificationsPrefsDescOrders => 'إدارة إشعارات الطلبات والتوصيل.';

  @override
  String get notificationsPrefsDescWallet =>
      'إدارة إشعارات المحفظة والمدفوعات.';

  @override
  String get notificationsPrefsDescAccount => 'إدارة إشعارات الحساب والموافقة.';

  @override
  String get notificationsPrefsDescCatalog =>
      'إدارة إشعارات المنتجات والكتالوج.';

  @override
  String get notificationsPrefsDescViolations => 'إدارة إشعارات المخالفات.';

  @override
  String get notificationsPrefsDescSystem => 'إدارة إشعارات النظام والإعلانات.';

  @override
  String get notificationsChannelPush => 'الإشعارات المنبثقة';

  @override
  String get notificationsChannelEmail => 'البريد الإلكتروني';

  @override
  String get notificationsChannelSms => 'الرسائل النصية';

  @override
  String get notificationsChannelPushDesc => 'استلام إشعارات على الجهاز.';

  @override
  String get notificationsChannelEmailDesc =>
      'استلام تحديثات عبر البريد الإلكتروني.';

  @override
  String get notificationsChannelSmsDesc =>
      'استلام تنبيهات عبر الرسائل النصية.';

  @override
  String get notificationsActionTrackOrder => 'تتبع الطلب';

  @override
  String get notificationsActionShopNow => 'تسوق الآن';

  @override
  String get notificationsActionReceivePoints => 'استلام النقاط';

  @override
  String get notificationsActionChatNow => 'دردش الآن';

  @override
  String get notificationsActionViewDetails => 'عرض التفاصيل';

  @override
  String get notificationsTimeNow => 'الآن';

  @override
  String notificationsTimeMinutesAgo(String count) {
    return '$count دقيقة';
  }

  @override
  String notificationsTimeHoursAgo(String count) {
    return '$count ساعة';
  }

  @override
  String get notificationsTimeYesterdayShort => 'أمس';

  @override
  String get notificationsFbTitleOrderPlaced => 'طلب جديد';

  @override
  String get notificationsFbTitleOrderConfirmed => 'تم تأكيد الطلب';

  @override
  String get notificationsFbTitleOrderCancelled => 'تم إلغاء الطلب';

  @override
  String get notificationsFbTitleOrderRejected => 'تم رفض الطلب';

  @override
  String get notificationsFbTitleOrderOnTheWay => 'الطلب في الطريق';

  @override
  String get notificationsFbTitleOrderDelivered => 'تم توصيل الطلب';

  @override
  String get notificationsFbTitleDeliveryOffered => 'عرض توصيل جديد';

  @override
  String get notificationsFbTitleDeliveryAssigned => 'تم تخصيص طلب لك';

  @override
  String get notificationsFbTitleDeliveryPickedUp => 'تم استلام الطلب';

  @override
  String get notificationsFbTitleDeliveryCompleted => 'تم إكمال التوصيل';

  @override
  String get notificationsFbTitleWalletCredited => 'إيداع في المحفظة';

  @override
  String get notificationsFbTitleWalletDebited => 'خصم من المحفظة';

  @override
  String get notificationsFbTitleWalletPayoutProcessed => 'تم معالجة الدفع';

  @override
  String get notificationsFbTitleAccountApproved => 'تم قبول الحساب';

  @override
  String get notificationsFbTitleAccountRejected => 'تم رفض الحساب';

  @override
  String get notificationsFbTitleAccountSuspended => 'تم تعليق الحساب';

  @override
  String get notificationsFbTitleCatalogReviewApproved => 'تم قبول المنتج';

  @override
  String get notificationsFbTitleCatalogReviewRejected => 'تم رفض المنتج';

  @override
  String get notificationsFbTitleViolationIssued => 'تم إصدار مخالفة';

  @override
  String get notificationsFbTitleViolationStatusChanged =>
      'تم تحديث حالة المخالفة';

  @override
  String get notificationsFbTitleSystemAnnouncement => 'إعلان عام';

  @override
  String get notificationsFbTitleSupportChatMsgReceived => 'رسالة جديدة';

  @override
  String get notificationsFbTitleSupportTicketCreated => 'تم إنشاء تذكرة دعم';

  @override
  String get notificationsFbTitleSupportTicketStatusChanged =>
      'تحديث حالة التذكرة';

  @override
  String get notificationsFbTitleSupportTicketReplyReceived =>
      'رد جديد على التذكرة';

  @override
  String get notificationsFbTitleDefault => 'إشعار';

  @override
  String get notificationsFbBodyOrderPlaced =>
      'لديك طلب جديد، يرجى مراجعته في أقرب وقت.';

  @override
  String get notificationsFbBodyOrderConfirmed => 'تم تأكيد طلبك بنجاح.';

  @override
  String get notificationsFbBodyOrderCancelled =>
      'تم إلغاء الطلب، لمزيد من التفاصيل تفضل بزيارة صفحة الطلبات.';

  @override
  String get notificationsFbBodyOrderRejected =>
      'تم رفض الطلب، لمزيد من التفاصيل راجع صفحة الطلبات.';

  @override
  String get notificationsFbBodyOrderOnTheWay => 'الطلب في الطريق إليك الآن.';

  @override
  String get notificationsFbBodyOrderDelivered =>
      'تم توصيل الطلب بنجاح. نشكرك على تعاملكم معنا.';

  @override
  String get notificationsFbBodyDeliveryOffered =>
      'يوجد عرض توصيل جديد متاح لك، اضغط للعرض.';

  @override
  String get notificationsFbBodyDeliveryAssigned =>
      'تم تخصيص طلب توصيل لك بنجاح.';

  @override
  String get notificationsFbBodyDeliveryPickedUp =>
      'تم استلام الطلب من المتجر بنجاح.';

  @override
  String get notificationsFbBodyDeliveryCompleted =>
      'تهانينا! تم إكمال عملية التوصيل بنجاح.';

  @override
  String get notificationsFbBodyWalletCredited =>
      'تم إيداع مبلغ في محفظتك بنجاح.';

  @override
  String get notificationsFbBodyWalletDebited => 'تم خصم مبلغ من محفظتك.';

  @override
  String get notificationsFbBodyWalletPayoutProcessed =>
      'تم معالجة طلب السحب من المحفظة.';

  @override
  String get notificationsFbBodyAccountApproved =>
      'مبروك! تم قبول حسابك كبائع. يمكنك الآن إضافة منتجاتك.';

  @override
  String get notificationsFbBodyAccountRejected =>
      'عذراً، لم يتم قبول حسابك. راجع بياناتك ثم أعد الإرسال.';

  @override
  String get notificationsFbBodyAccountSuspended =>
      'تم تعليق حسابك مؤقتاً. راجع البريد الإلكتروني للتفاصيل.';

  @override
  String get notificationsFbBodyCatalogReviewApproved =>
      'تم قبول المنتج وأصبح متاحاً في الكتالوج.';

  @override
  String get notificationsFbBodyCatalogReviewRejected =>
      'لم يتم قبول المنتج. يرجى مراجعة أسباب الرفض.';

  @override
  String get notificationsFbBodyViolationIssued =>
      'تم إصدار مخالفة جديدة على حسابك. اضغط للتفاصيل.';

  @override
  String get notificationsFbBodyViolationStatusChanged =>
      'تم تحديث حالة المخالفة. اضغط لعرض التفاصيل.';

  @override
  String get notificationsFbBodySystemAnnouncement =>
      'لديك إعلان جديد من التطبيق، اضغط للمزيد من التفاصيل.';

  @override
  String get notificationsFbBodySupportTicketCreated =>
      'تم إنشاء تذكرتك بنجاح، سيتواصل معك فريق الدعم قريباً.';

  @override
  String get notificationsFbBodySupportTicketStatusChanged =>
      'تم تحديث حالة تذكرتك. اضغط للدردشة.';

  @override
  String get notificationsFbBodySupportTicketReplyReceived =>
      'لديك رد جديد على تذكرتك، اضغط للدردشة.';

  @override
  String get notificationsFbBodySupportChatMsgReceived =>
      'لديك رسالة جديدة من فريق الدعم.';

  @override
  String get notificationsFbBodyDefault =>
      'لديك إشعار جديد، اضغط لعرض التفاصيل.';

  @override
  String get attachmentLimitReached => 'يمكنك إرفاق حتى 5 صور لكل تذكرة.';

  @override
  String get attachmentOpenFailed =>
      'تعذر فتح هذا المرفق. يرجى المحاولة مرة أخرى.';

  @override
  String get attachmentPickFailed =>
      'تعذر إرفاق هذه الصورة. يرجى المحاولة مرة أخرى.';

  @override
  String get attachmentSourceCamera => 'التقاط صورة';

  @override
  String get attachmentSourceDocument => 'اختيار مستند (PDF)';

  @override
  String get attachmentSourceGallery => 'اختيار من المعرض';

  @override
  String get attachmentTooLarge =>
      'هذه الصورة كبيرة جدًا. يرجى اختيار صورة أصغر من 8 ميجابايت.';

  @override
  String get attachmentUnsupportedFormat =>
      'صيغة هذه الصورة غير مدعومة. يرجى اختيار صورة بصيغة JPEG أو PNG أو WEBP.';

  @override
  String get authPasswordPolicyError =>
      'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وأن تحتوي على حروف وأرقام.';

  @override
  String get authTooManyAttemptsError =>
      'تم تجاوز عدد المحاولات المسموح. يرجى الانتظار قليلًا ثم المحاولة مرة أخرى.';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonConfirm => 'تأكيد';

  @override
  String get commonEmailAddressLabel => 'البريد الالكتروني';

  @override
  String get commonEmailRequired => 'البريد مطلوب';

  @override
  String get commonEnterEmailHint => 'أدخل البريد الالكتروني الخاص بك هنا';

  @override
  String get commonEnterPasswordHint => 'أدخل كلمة المرور ألخاصه بك  هنا';

  @override
  String get commonHidePassword => 'إخفاء كلمة المرور';

  @override
  String get commonInvalidEmail => 'من فضلك ضع بريد صالح';

  @override
  String get commonMore => 'المزيد';

  @override
  String get commonOrderDetails => 'تفاصيل الطلب';

  @override
  String get commonPasswordLabel => 'كلمة المرور';

  @override
  String get commonPasswordMinLength => 'يجب ألا يقل طول كلمة المرور عن 6 أحرف';

  @override
  String get commonPasswordRequired => 'كلمه السر مطلوبة';

  @override
  String get commonShowPassword => 'إظهار كلمة المرور';

  @override
  String get createPasswordSubtitle =>
      'يرجي إضافة كلمة مرور قوية للحفاظ علي بياناتك';

  @override
  String get createPasswordTitle => 'انشاء كلمة مرور جديدة';

  @override
  String get faqContactSupportCta => 'تواصل مع الدعم';

  @override
  String get faqEmptyMessage =>
      'لم يتم نشر أي أسئلة شائعة بعد. يرجى المحاولة لاحقًا.';

  @override
  String get faqEmptyTitle => 'لا توجد أسئلة بعد';

  @override
  String get faqLoadErrorMessage =>
      'تعذر تحميل الأسئلة الشائعة. يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get faqLoadErrorTitle => 'تعذر تحميل الأسئلة الشائعة';

  @override
  String get faqNoResultsMessage => 'لا توجد أسئلة مطابقة لبحثك.';

  @override
  String get faqSearchHint => 'ابحث عن سؤالك..';

  @override
  String get faqServerErrorMessage =>
      'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get faqSubtitle => 'تعرف على كل ما يخص ناو دليفري';

  @override
  String get faqTitle => 'الأسئلة الشائعة';

  @override
  String get forgotPasswordRequestError =>
      'تعذر إرسال رمز إعادة التعيين باستخدام البريد الإلكتروني المدخل.';

  @override
  String get forgotPasswordRequestOtp => 'طلب OTP';

  @override
  String get forgotPasswordSubtitle =>
      'سوف يتم ارسال التحقق التفعيل على بريدك الالكتروني';

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور';

  @override
  String get helpCenterTitle => 'مركز المساعدة';

  @override
  String get helpHeroSubtitle =>
      'لم تجد الإجابة التي كنت تبحث عنها؟ اتصل بمركز الدعم لدينا!';

  @override
  String get helpHeroTitle => 'كيف يمكننا المساعدة؟';

  @override
  String get helpSupportTicketsDesc => 'تابع شكاويك واستفساراتك مع فريق الدعم';

  @override
  String get helpSupportTicketsTitle => 'تذكرة الدعم الفني';

  @override
  String get helpWriteMessageHint => 'اكتب رسالتك هنا..';

  @override
  String get invalidVerificationCode => 'رمز التحقق غير صحيح أو انتهت صلاحيته.';

  @override
  String get languageTitle => 'اللغة';

  @override
  String get legalContentEmptyMessage =>
      'لم يتم نشر هذا المستند بعد. يرجى المحاولة لاحقًا.';

  @override
  String get legalContentEmptyTitle => 'لا يوجد محتوى بعد';

  @override
  String legalContentLastUpdated(String date) {
    return 'آخر تحديث: $date';
  }

  @override
  String get legalContentLoadErrorMessage =>
      'تعذر تحميل هذا المستند. يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get legalContentLoadErrorTitle => 'تعذر تحميل المستند';

  @override
  String get legalContentServerErrorMessage =>
      'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get loginForgotPassword => 'نسيت كلمة السر؟';

  @override
  String get loginInvalidCredentials =>
      'بيانات الدخول غير صحيحة أو أن هذا الحساب ليس حساب مورد.';

  @override
  String get loginNetworkError => 'تعذر الاتصال بالخادم. حاول مرة أخرى.';

  @override
  String get loginSubtitle =>
      'يرجى تسجيل الدخول لتفعيل حالة الاتصال، وبدء استقبال الطلبات';

  @override
  String get loginSuspendedError => 'تم إيقاف حساب المورد هذا.';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get loginUnexpectedError =>
      'حدث خطأ أثناء تسجيل الدخول. حاول مرة أخرى.';

  @override
  String get loginVendorOnlyError =>
      'يسمح هذا التطبيق بتسجيل دخول الموردين فقط.';

  @override
  String get moreHelpCenterSubtitle =>
      'تذاكر الدعم، سياسة الخصوصية - الشروط والأحكام';

  @override
  String get moreLanguageSubtitle => 'التحكم في لغه التطبيق';

  @override
  String get moreLogout => 'تسجيل الخروج ';

  @override
  String get moreLogoutConfirmMessage =>
      'سوف يتطلب منك إدخال معلومات تسجيل الدخول مرة أخرى.';

  @override
  String get moreLogoutConfirmTitle => 'تسجيل الخروج؟';

  @override
  String get moreLogoutFailedMessage =>
      'تعذر الاتصال بالخادم لتسجيل الخروج، لكن تم تسجيل خروجك من هذا الجهاز.';

  @override
  String get moreLogoutSubtitle =>
      'سوف يتطلب منك تسجيل معلومات الدخول مرة أخري';

  @override
  String get moreProfileSubtitle => 'تعديل البيانات - الدخول وكلمة السر';

  @override
  String get moreProfileTitle => 'الملف الشخصي';

  @override
  String get moreSuggestionsSubtitle =>
      ' شاركنا أفكارك وساعد في تطوير مجتمع ناو دليفري';

  @override
  String get navProducts => 'المنتجات';

  @override
  String get navRequests => 'الطلبات';

  @override
  String get notificationsFieldSubCategory => 'الفئة الفرعية';

  @override
  String get notificationsFieldCategory => 'الفئة';

  @override
  String get notificationsFieldProduct => 'المنتج';

  @override
  String get notificationsFieldSku => 'كود المنتج';

  @override
  String get notificationsFieldName => 'الاسم';

  @override
  String get notificationsTitle => 'الاشعارات';

  @override
  String get notificationsToday => 'اليوم';

  @override
  String get notificationsYesterday => 'أمس';

  @override
  String get orderActionErrorMessage => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get orderActionErrorMessageNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.';

  @override
  String get orderApprove => 'موافقة';

  @override
  String get orderCountdownLabel => 'الوقت المتبقي لتاكيد الطلب';

  @override
  String get orderCustomerComment => 'تعليق العميل';

  @override
  String get orderIsReady =>
      'الطلب جاهز، المندوب في الطريق إليك الاستلام الطلب';

  @override
  String get orderLocationLabel => 'الموقع :';

  @override
  String get orderNumberLabel => 'رقم الطلب :';

  @override
  String orderQuantityLabel(String count) {
    return 'الكمية: $count';
  }

  @override
  String get orderReadyForDelivery => 'جاهز للتسليم';

  @override
  String get orderReject => 'رفض';

  @override
  String get orderStatusCancelled => 'ملغي';

  @override
  String get orderStatusCompleted => 'مكتمل';

  @override
  String get orderStatusDelivery => 'جاري التوصيل';

  @override
  String get orderStatusRejected => 'مرفوض';

  @override
  String get orderStatusReturned => 'مرتجع';

  @override
  String get orderSummaryDelivery => 'التوصيل';

  @override
  String get orderSummarySubtotal => 'المجموع الفرعي';

  @override
  String get orderSummaryTitle => 'ملخص الطلب';

  @override
  String get orderSummaryTotal => 'إجمالي الطلب :';

  @override
  String get orderSummaryVat => 'إجمالي ضريبة القيمة المضافة.';

  @override
  String get orderTimelineStatusAccepted => 'تم القبول';

  @override
  String get orderTimelineStatusCancelled => 'ملغي';

  @override
  String get orderTimelineStatusDelivered => 'تم التوصيل';

  @override
  String get orderTimelineStatusOnTheWay => 'في الطريق للتوصيل';

  @override
  String get orderTimelineStatusPending => 'تم إنشاء الطلب';

  @override
  String get orderTimelineStatusPreparing => 'قيد التحضير';

  @override
  String get orderTimelineStatusReady => 'جاهز للاستلام';

  @override
  String get orderTimelineStatusRejected => 'مرفوض';

  @override
  String get orderTotalLabel => 'إجمالي الطلب :';

  @override
  String get orderTracking => 'متابعة الطلب';

  @override
  String get orderWaitingCourier => 'بانتظار وصول المندوب...';

  @override
  String get ordersEmptyInPreparation => 'لا يوجد طلبات قيد التجهيز';

  @override
  String get ordersEmptyLog => 'لا يوجد طلبات في السجل';

  @override
  String get ordersEmptyNew => 'لا يوجد طلبات حاليا';

  @override
  String get ordersLoadErrorMessage =>
      'تعذر تحميل طلباتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get ordersLoadErrorTitle => 'تعذر تحميل الطلبات';

  @override
  String get ordersTabInPreparation => 'قيد التجهيز';

  @override
  String get ordersTabLog => 'سجل الطلبات';

  @override
  String get ordersTabNew => 'الطلبات الجديدة';

  @override
  String get passwordHintConfirm => 'ادخل تاكيد كلمه المرور هنا';

  @override
  String get passwordLabelConfirm => 'تاكيد كلمة المرور';

  @override
  String get passwordMismatch => 'تاكيد كلمة المرور غير متطابقة مع كلمة المرور';

  @override
  String get passwordRuleCase => 'تحتوي على حروف كبيرة وصغيرة';

  @override
  String get passwordRuleMatch => 'كلمتي المرور متطابقتين';

  @override
  String get passwordRuleMinChars => '8 حروف علي الاقل';

  @override
  String get passwordRuleNumber => 'تحتوي على رقم واحد على الأقل';

  @override
  String get privacyPolicyDesc => 'كيف نحمي ونعالج بياناتك الشخصية';

  @override
  String get privacyPolicyTitle => 'سياسة الخصوصية';

  @override
  String get productAvailabilityConflictError =>
      'تم تحديث هذا المنتج من مكان آخر، جاري تحديث القائمة...';

  @override
  String get productAvailabilityUpdateError =>
      'تعذر تحديث حالة التوفر، يرجى المحاولة مرة أخرى.';

  @override
  String get productAvailable => 'متوفر';

  @override
  String get productNotAvailable => 'غير متوفر';

  @override
  String get productOutOfStockCannotEnable =>
      'هذا المنتج نفذ من المخزون ولا يمكن جعله متوفراً، يرجى إعادة تخزينه أولاً.';

  @override
  String get productsEmptyMessage =>
      'عذراً، لم يتم العثور على الكلمة التي أدخلتها، يرجى التحقق مرة أخرى أو البحث باستخدام كلمة رئيسية أخرى.';

  @override
  String get productsEmptyTitle => 'لم يتم العثور على اي منتج';

  @override
  String get productsLoadErrorMessage =>
      'تعذر تحميل منتجاتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.';

  @override
  String get productsLoadErrorTitle => 'تعذر تحميل المنتجات';

  @override
  String get productsManagementTitle => 'أدارة المنتجات';

  @override
  String get productsPartialLoadMessage =>
      'تعذر تحميل بعض المنتجات. يتم عرض النتائج المتاحة حالياً.';

  @override
  String get productsSearchHint => 'البحث عن منتج..';

  @override
  String get productsUnnamedProduct => 'منتج بدون اسم';

  @override
  String get profileChangePhoto => 'تغيير الصورة';

  @override
  String get profileCityFallback => 'غير محدد';

  @override
  String get profileCityLabel => 'المدينة';

  @override
  String get profileCountryLabel => 'الدولة';

  @override
  String get profileCountrySaudiArabia => 'المملكة العربية السعودية';

  @override
  String get profileDiscardButton => 'تجاهل';

  @override
  String get profileDiscardChangesMessage =>
      'لديك تغييرات غير محفوظة سيتم فقدانها.';

  @override
  String get profileDiscardChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get profileEditTitle => 'تعديل الملف الشخصي';

  @override
  String get profileEmailLabel => 'البريد الإلكتروني';

  @override
  String get profileLoadErrorMessage =>
      'تعذر تحميل بياناتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get profileLoadErrorTitle => 'تعذر تحميل الملف الشخصي';

  @override
  String get profilePhoneLabel => 'رقم الجوال';

  @override
  String get profilePhotoSourceCamera => 'التقط صورة';

  @override
  String get profilePhotoSourceGallery => 'اختر من المعرض';

  @override
  String get profilePhotoUpdateFailed =>
      'تعذر تحديث الصورة الشخصية. يرجى المحاولة مرة أخرى.';

  @override
  String get profilePhotoUpdateFailedNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.';

  @override
  String get profileSaveButton => 'حفظ التعديلات';

  @override
  String get profileSaveFailed => 'تعذر حفظ التعديلات. يرجى المحاولة مرة أخرى.';

  @override
  String get profileSaveFailedNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.';

  @override
  String get profileSaveSuccess => 'تم حفظ التعديلات بنجاح.';

  @override
  String get profileServerErrorMessage =>
      'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.';

  @override
  String get profileUsernameLabel => 'اسم المستخدم';

  @override
  String get profileUsernameEnglishLabel => 'اسم المستخدم (بالإنجليزية)';

  @override
  String get profileUsernameArabicLabel => 'اسم المستخدم (بالعربية)';

  @override
  String get requestDeniedConfirm => 'رفض';

  @override
  String get requestDeniedReasonHint =>
      'أدخل سبب الفرفض الخاص بك هنا بالتفصيل..';

  @override
  String get requestDeniedReasonTitle => 'سبب الرفض';

  @override
  String get requestDeniedReversal => 'تراجع';

  @override
  String get requestDeniedTitle => 'رفض الطلب';

  @override
  String get requestDeniedWarningBody =>
      ' رفض الطلبات دون سبب هام جداً يخالف شروط الاستخدام و رفض طلبات الشراء المتكررة تعرض حسابك للحظر بالاضافة لخفض تقييم المتجر.';

  @override
  String get requestDeniedWarningPrefix => 'تنبيه: ';

  @override
  String get retryButtonLabel => 'إعادة المحاولة';

  @override
  String get searchResultsFound => ' تم العثور ';

  @override
  String get searchResultsOf => 'نتائج';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get splashVendorLabel => 'البائع';

  @override
  String get storeClosedBody =>
      'لن تتمكن من استقبال أي طلبات جديدة من العملاء طالما أن حالة المتجر \"مغلق\". يرجى تفعيل زر \"حالة المتجر\" في الأعلى لتبدأ في استقبال الطلبات فوراً.';

  @override
  String get storeClosedTitle => 'متجرك مغلق حالياً ';

  @override
  String storeCodeLabel(String code) {
    return 'كود المتجر : $code';
  }

  @override
  String get storeStatusActive => 'فعال';

  @override
  String get storeStatusClosed => 'مغلق';

  @override
  String get storeStatusTitle => 'حالة المتجر';

  @override
  String get submissionDateLabel => 'تاريخ الإرسال';

  @override
  String get submissionDetailsSectionTitle => 'تفاصيل الطلب';

  @override
  String get submissionDetailsTitle => 'تفاصيل الطلب';

  @override
  String get submissionMessageLabel => 'رسالتك';

  @override
  String get submissionNoReplyYet => 'لا يوجد رد بعد — سنرد هنا فور توفره.';

  @override
  String get submissionReferenceLabel => 'الرقم المرجعي';

  @override
  String get submissionReplyLabel => 'رد الدعم';

  @override
  String get submissionStatusInReview => 'قيد المراجعة';

  @override
  String get submissionStatusLabel => 'حالة الطلب';

  @override
  String get submissionStatusNew => 'جديد';

  @override
  String get submissionStatusResolved => 'تم الحل';

  @override
  String get submissionTypeLabel => 'النوع';

  @override
  String get submissionsEmpty => 'لم تقم بإرسال أي شيء بعد.';

  @override
  String get submissionsLoadErrorMessage =>
      'تعذر تحميل طلباتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.';

  @override
  String get submissionsLoadErrorTitle => 'تعذر تحميل الطلبات';

  @override
  String get submissionsLoadMoreFailedMessage =>
      'تعذر تحميل المزيد من الطلبات. يرجى المحاولة مرة أخرى.';

  @override
  String get submissionsSubmitNewCta => 'تقديم اقتراح او شكوي';

  @override
  String get suggestionTypeComplaint => 'شكوى';

  @override
  String get suggestionTypeSuggestion => 'اقتراح';

  @override
  String get suggestionsInvalidSaudiMobile =>
      'يرجى إدخال رقم جوال سعودي صحيح يبدأ بـ 05 ويتكون من 10 أرقام.';

  @override
  String get suggestionsMessageHint => 'اكتب مقترحك أو مرئياتك الخاص بك هنا';

  @override
  String get suggestionsMobileHint => 'أدخل رقم الجوال الخاص بك هنا';

  @override
  String get suggestionsMobileLabel => 'رقم الجوال';

  @override
  String get suggestionsNameHint => 'أدخل الاسم الكريم الخاص بك هنا';

  @override
  String get suggestionsNameLabel => 'الاسم';

  @override
  String get suggestionsSubmit => 'تقديم الاقتراح';

  @override
  String get suggestionsSubmitFailed =>
      'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.';

  @override
  String get suggestionsSubmitFailedNetwork =>
      'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.';

  @override
  String get suggestionsSubmitSuccess => 'تم إرسال رسالتك بنجاح.';

  @override
  String get suggestionsTitle => 'المقترحات والشكاوى';

  @override
  String get supportTicketsEmpty => 'لم تقم بفتح أي تذاكر دعم حتى الآن.';

  @override
  String get supportTicketsLoadFailed =>
      'تعذر تحميل تذاكر الدعم. يرجى المحاولة مرة أخرى.';

  @override
  String get supportTicketsNoResults =>
      'لا توجد تذاكر مطابقة لبحثك أو الفلتر المحدد.';

  @override
  String get supportTicketsOpenAttachmentTooltip => 'فتح المرفق';

  @override
  String get supportTicketsRemoveAttachmentTooltip => 'إزالة المرفق';

  @override
  String get supportTicketsSearchHint => 'ابحث برقم التذكرة أو العنوان';

  @override
  String get supportTicketsSendButtonTooltip => 'إرسال الرسالة';

  @override
  String get supportTicketsSendFailed =>
      'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.';

  @override
  String get termsConditionsDesc => 'قواعد وضوابط استخدام تطبيق NOW';

  @override
  String get termsConditionsTitle => 'الشروط والأحكام';

  @override
  String get ticketAttachmentsFormatsNote =>
      'صيغ الصور المدعومة: JPEG, PNG, JPG, WEBP\n(الحد الأقصى للحجم 8 ميجابايت للصور، 15 ميجابايت لملفات PDF)';

  @override
  String get ticketAttachmentsLabel => 'المرفقات وإثبات المشكلة';

  @override
  String get ticketAttachmentsUploadCta => 'انقر للتحميل';

  @override
  String get ticketCategoryBranchesInventory => 'الفروع والمخزون';

  @override
  String get ticketCategoryFinancial => 'مالي';

  @override
  String get ticketCategoryHint => 'اختر نوع القسم / التصنيف الخاص بك هنا';

  @override
  String get ticketCategoryLabel => 'نوع القسم / التصنيف';

  @override
  String get ticketCategoryOrdersAndBanners => 'الطلبات والبانرات';

  @override
  String get ticketCategoryOther => 'أخرى';

  @override
  String get ticketCategoryTechnical => 'فني';

  @override
  String get ticketClosedNotice =>
      'هذه التذكرة مغلقة ولا يمكن إرسال المزيد من الردود عليها.';

  @override
  String get ticketCreateNew => 'فتح تذكرة جديده';

  @override
  String get ticketCreateSubmit => 'إنشاء تذكرة جديدة';

  @override
  String get ticketDescriptionHint => 'اكتب شرح المشكلة الخاص بك هنا';

  @override
  String get ticketDescriptionLabel => 'شرح المشكلة';

  @override
  String ticketNumber(String number) {
    return 'تذكرة رقم $number#';
  }

  @override
  String get ticketStatusClosed => 'مغلقة';

  @override
  String get ticketStatusFilterAll => 'الكل';

  @override
  String get ticketStatusPending => 'قيد الانتظار';

  @override
  String get ticketStatusProcessing => 'قيد المعالجة';

  @override
  String get ticketStatusUnderReview => 'قيد المراجعة';

  @override
  String get ticketTitleHint => 'أدخل عنوان المشكلة الخاص بك هنا';

  @override
  String get ticketTitleLabel => 'عنوان المشكلة';

  @override
  String get verificationChangeEmail => 'تغير بريدك الالكتروني';

  @override
  String verificationCodeSentTo(String email) {
    return 'تم ارسال رمز  مكون من 5 أرقام على بريدك الالكتروني\n($email)، ';
  }

  @override
  String get verificationPasteCode => 'لصق الرمز';

  @override
  String get verificationResendIn => ' اعادة الارسال';

  @override
  String get verificationResendQuestion => 'لم أتلق الرمز';

  @override
  String get verificationTitle => 'رمز التحقق';
}
