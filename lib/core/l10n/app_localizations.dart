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

  /// No description provided for @commonConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get commonConfirm;

  /// No description provided for @commonEmailAddressLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الالكتروني'**
  String get commonEmailAddressLabel;

  /// No description provided for @commonEmailRequired.
  ///
  /// In ar, this message translates to:
  /// **'البريد مطلوب'**
  String get commonEmailRequired;

  /// No description provided for @commonEnterEmailHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الالكتروني الخاص بك هنا'**
  String get commonEnterEmailHint;

  /// No description provided for @commonEnterPasswordHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل كلمة المرور ألخاصه بك  هنا'**
  String get commonEnterPasswordHint;

  /// No description provided for @commonInvalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'من فضلك ضع بريد صالح'**
  String get commonInvalidEmail;

  /// No description provided for @commonMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get commonMore;

  /// No description provided for @commonOrderDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get commonOrderDetails;

  /// No description provided for @commonPasswordLabel.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get commonPasswordLabel;

  /// No description provided for @commonPasswordMinLength.
  ///
  /// In ar, this message translates to:
  /// **'يجب ألا يقل طول كلمة المرور عن 6 أحرف'**
  String get commonPasswordMinLength;

  /// No description provided for @commonPasswordRequired.
  ///
  /// In ar, this message translates to:
  /// **'كلمه السر مطلوبة'**
  String get commonPasswordRequired;

  /// No description provided for @createPasswordSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يرجي إضافة كلمة مرور قوية للحفاظ علي بياناتك'**
  String get createPasswordSubtitle;

  /// No description provided for @createPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'انشاء كلمة مرور جديدة'**
  String get createPasswordTitle;

  /// No description provided for @forgotPasswordRequestOtp.
  ///
  /// In ar, this message translates to:
  /// **'طلب OTP'**
  String get forgotPasswordRequestOtp;

  /// No description provided for @forgotPasswordRequestError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رمز إعادة التعيين باستخدام البريد الإلكتروني المدخل.'**
  String get forgotPasswordRequestError;

  /// No description provided for @authPasswordPolicyError.
  ///
  /// In ar, this message translates to:
  /// **'يجب أن تتكون كلمة المرور من 8 أحرف على الأقل وأن تحتوي على حروف وأرقام.'**
  String get authPasswordPolicyError;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سوف يتم ارسال التحقق التفعيل على بريدك الالكتروني'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور'**
  String get forgotPasswordTitle;

  /// No description provided for @helpCenterTitle.
  ///
  /// In ar, this message translates to:
  /// **'مركز المساعدة'**
  String get helpCenterTitle;

  /// No description provided for @helpHeroSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'لم تجد الإجابة التي كنت تبحث عنها؟ اتصل بمركز الدعم لدينا!'**
  String get helpHeroSubtitle;

  /// No description provided for @helpHeroTitle.
  ///
  /// In ar, this message translates to:
  /// **'كيف يمكننا المساعدة؟'**
  String get helpHeroTitle;

  /// No description provided for @helpSupportTicketsDesc.
  ///
  /// In ar, this message translates to:
  /// **'تابع شكاويك واستفساراتك مع فريق الدعم'**
  String get helpSupportTicketsDesc;

  /// No description provided for @helpSupportTicketsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة الدعم الفني'**
  String get helpSupportTicketsTitle;

  /// No description provided for @faqTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة الشائعة'**
  String get faqTitle;

  /// No description provided for @faqSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تعرف على كل ما يخص ناو دليفري'**
  String get faqSubtitle;

  /// No description provided for @faqSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن سؤالك..'**
  String get faqSearchHint;

  /// No description provided for @faqLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الأسئلة الشائعة'**
  String get faqLoadErrorTitle;

  /// No description provided for @faqLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الأسئلة الشائعة. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get faqLoadErrorMessage;

  /// No description provided for @faqServerErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get faqServerErrorMessage;

  /// No description provided for @faqEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسئلة بعد'**
  String get faqEmptyTitle;

  /// No description provided for @faqEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم نشر أي أسئلة شائعة بعد. يرجى المحاولة لاحقًا.'**
  String get faqEmptyMessage;

  /// No description provided for @faqNoResultsMessage.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد أسئلة مطابقة لبحثك.'**
  String get faqNoResultsMessage;

  /// No description provided for @faqContactSupportCta.
  ///
  /// In ar, this message translates to:
  /// **'تواصل مع الدعم'**
  String get faqContactSupportCta;

  /// No description provided for @supportTicketsLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل تذاكر الدعم. يرجى المحاولة مرة أخرى.'**
  String get supportTicketsLoadFailed;

  /// No description provided for @supportTicketsSendFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.'**
  String get supportTicketsSendFailed;

  /// No description provided for @supportTicketsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بفتح أي تذاكر دعم حتى الآن.'**
  String get supportTicketsEmpty;

  /// No description provided for @supportTicketsNoResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تذاكر مطابقة لبحثك أو الفلتر المحدد.'**
  String get supportTicketsNoResults;

  /// No description provided for @supportTicketsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث برقم التذكرة أو العنوان'**
  String get supportTicketsSearchHint;

  /// No description provided for @ticketStatusFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get ticketStatusFilterAll;

  /// No description provided for @helpWriteMessageHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالتك هنا..'**
  String get helpWriteMessageHint;

  /// No description provided for @ticketStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'قيد الانتظار'**
  String get ticketStatusPending;

  /// No description provided for @ticketStatusProcessing.
  ///
  /// In ar, this message translates to:
  /// **'قيد المعالجة'**
  String get ticketStatusProcessing;

  /// No description provided for @ticketStatusUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get ticketStatusUnderReview;

  /// No description provided for @ticketStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get ticketStatusClosed;

  /// No description provided for @ticketClosedNotice.
  ///
  /// In ar, this message translates to:
  /// **'هذه التذكرة مغلقة ولا يمكن إرسال المزيد من الردود عليها.'**
  String get ticketClosedNotice;

  /// No description provided for @attachmentTooLarge.
  ///
  /// In ar, this message translates to:
  /// **'هذه الصورة كبيرة جدًا. يرجى اختيار صورة أصغر من 8 ميجابايت.'**
  String get attachmentTooLarge;

  /// No description provided for @attachmentLimitReached.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إرفاق حتى 5 صور لكل تذكرة.'**
  String get attachmentLimitReached;

  /// No description provided for @attachmentPickFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرفاق هذه الصورة. يرجى المحاولة مرة أخرى.'**
  String get attachmentPickFailed;

  /// No description provided for @attachmentOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر فتح هذا المرفق. يرجى المحاولة مرة أخرى.'**
  String get attachmentOpenFailed;

  /// No description provided for @attachmentSourceGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من المعرض'**
  String get attachmentSourceGallery;

  /// No description provided for @attachmentSourceCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get attachmentSourceCamera;

  /// No description provided for @attachmentSourceDocument.
  ///
  /// In ar, this message translates to:
  /// **'اختيار مستند (PDF)'**
  String get attachmentSourceDocument;

  /// No description provided for @attachmentUnsupportedFormat.
  ///
  /// In ar, this message translates to:
  /// **'صيغة هذه الصورة غير مدعومة. يرجى اختيار صورة بصيغة JPEG أو PNG أو WEBP.'**
  String get attachmentUnsupportedFormat;

  /// No description provided for @ticketCategoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'نوع التذكرة'**
  String get ticketCategoryLabel;

  /// No description provided for @ticketCategoryTechnical.
  ///
  /// In ar, this message translates to:
  /// **'فني'**
  String get ticketCategoryTechnical;

  /// No description provided for @ticketCategoryFinancial.
  ///
  /// In ar, this message translates to:
  /// **'مالي'**
  String get ticketCategoryFinancial;

  /// No description provided for @ticketCategoryOrdersAndBanners.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات والبانرات'**
  String get ticketCategoryOrdersAndBanners;

  /// No description provided for @ticketCategoryBranchesInventory.
  ///
  /// In ar, this message translates to:
  /// **'الفروع والمخزون'**
  String get ticketCategoryBranchesInventory;

  /// No description provided for @ticketCategoryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get ticketCategoryOther;

  /// No description provided for @languageTitle.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get languageTitle;

  /// No description provided for @legalContentEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم نشر هذا المستند بعد. يرجى المحاولة لاحقًا.'**
  String get legalContentEmptyMessage;

  /// No description provided for @legalContentEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد محتوى بعد'**
  String get legalContentEmptyTitle;

  /// No description provided for @legalContentLastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {date}'**
  String legalContentLastUpdated(String date);

  /// No description provided for @legalContentLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل هذا المستند. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get legalContentLoadErrorMessage;

  /// No description provided for @legalContentLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المستند'**
  String get legalContentLoadErrorTitle;

  /// No description provided for @legalContentServerErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get legalContentServerErrorMessage;

  /// No description provided for @loginButton.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginButton;

  /// No description provided for @loginForgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة السر؟'**
  String get loginForgotPassword;

  /// No description provided for @loginInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'بيانات الدخول غير صحيحة أو أن هذا الحساب ليس حساب مورد.'**
  String get loginInvalidCredentials;

  /// No description provided for @loginNetworkError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر الاتصال بالخادم. حاول مرة أخرى.'**
  String get loginNetworkError;

  /// No description provided for @authTooManyAttemptsError.
  ///
  /// In ar, this message translates to:
  /// **'تم تجاوز عدد المحاولات المسموح. يرجى الانتظار قليلًا ثم المحاولة مرة أخرى.'**
  String get authTooManyAttemptsError;

  /// No description provided for @loginSuspendedError.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حساب المورد هذا.'**
  String get loginSuspendedError;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'يرجى تسجيل الدخول لتفعيل حالة الاتصال، وبدء استقبال الطلبات'**
  String get loginSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @loginUnexpectedError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء تسجيل الدخول. حاول مرة أخرى.'**
  String get loginUnexpectedError;

  /// No description provided for @loginVendorOnlyError.
  ///
  /// In ar, this message translates to:
  /// **'يسمح هذا التطبيق بتسجيل دخول الموردين فقط.'**
  String get loginVendorOnlyError;

  /// No description provided for @invalidVerificationCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز التحقق غير صحيح أو انتهت صلاحيته.'**
  String get invalidVerificationCode;

  /// No description provided for @moreLanguageSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'التحكم في لغه التطبيق'**
  String get moreLanguageSubtitle;

  /// No description provided for @moreLogout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج '**
  String get moreLogout;

  /// No description provided for @moreLogoutSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سوف يتطلب منك تسجيل معلومات الدخول مرة أخري'**
  String get moreLogoutSubtitle;

  /// No description provided for @moreHelpCenterSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تذاكر الدعم، سياسة الخصوصية - الشروط والأحكام'**
  String get moreHelpCenterSubtitle;

  /// No description provided for @moreProfileSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل البيانات - الدخول وكلمة السر'**
  String get moreProfileSubtitle;

  /// No description provided for @moreProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get moreProfileTitle;

  /// No description provided for @profileEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get profileEditTitle;

  /// No description provided for @profileSaveButton.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get profileSaveButton;

  /// No description provided for @profileUsernameLabel.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم'**
  String get profileUsernameLabel;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get profilePhoneLabel;

  /// No description provided for @profileEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get profileEmailLabel;

  /// No description provided for @profileCountryLabel.
  ///
  /// In ar, this message translates to:
  /// **'الدولة'**
  String get profileCountryLabel;

  /// No description provided for @profileCityLabel.
  ///
  /// In ar, this message translates to:
  /// **'المدينة'**
  String get profileCityLabel;

  /// No description provided for @profileCountrySaudiArabia.
  ///
  /// In ar, this message translates to:
  /// **'المملكة العربية السعودية'**
  String get profileCountrySaudiArabia;

  /// No description provided for @profileCityFallback.
  ///
  /// In ar, this message translates to:
  /// **'غير محدد'**
  String get profileCityFallback;

  /// No description provided for @profileLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الملف الشخصي'**
  String get profileLoadErrorTitle;

  /// No description provided for @profileLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل بياناتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get profileLoadErrorMessage;

  /// No description provided for @profileServerErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ من جانبنا. يرجى المحاولة مرة أخرى بعد قليل.'**
  String get profileServerErrorMessage;

  /// No description provided for @profileSaveSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التعديلات بنجاح.'**
  String get profileSaveSuccess;

  /// No description provided for @profileSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ التعديلات. يرجى المحاولة مرة أخرى.'**
  String get profileSaveFailed;

  /// No description provided for @profileSaveFailedNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get profileSaveFailedNetwork;

  /// No description provided for @profilePhotoUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث الصورة الشخصية. يرجى المحاولة مرة أخرى.'**
  String get profilePhotoUpdateFailed;

  /// No description provided for @profilePhotoUpdateFailedNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get profilePhotoUpdateFailedNetwork;

  /// No description provided for @profilePhotoSourceGallery.
  ///
  /// In ar, this message translates to:
  /// **'اختر من المعرض'**
  String get profilePhotoSourceGallery;

  /// No description provided for @profilePhotoSourceCamera.
  ///
  /// In ar, this message translates to:
  /// **'التقط صورة'**
  String get profilePhotoSourceCamera;

  /// No description provided for @moreSuggestionsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **' شاركنا أفكارك وساعد في تطوير مجتمع ناو دليفري'**
  String get moreSuggestionsSubtitle;

  /// No description provided for @navOrders.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get navOrders;

  /// No description provided for @navProducts.
  ///
  /// In ar, this message translates to:
  /// **'المنتجات'**
  String get navProducts;

  /// No description provided for @orderActionErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ ما. يرجى المحاولة مرة أخرى.'**
  String get orderActionErrorMessage;

  /// No description provided for @orderActionErrorMessageNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get orderActionErrorMessageNetwork;

  /// No description provided for @orderApprove.
  ///
  /// In ar, this message translates to:
  /// **'موافقة'**
  String get orderApprove;

  /// No description provided for @orderCountdownLabel.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المتبقي لتاكيد الطلب'**
  String get orderCountdownLabel;

  /// No description provided for @orderCustomerComment.
  ///
  /// In ar, this message translates to:
  /// **'تعليق العميل'**
  String get orderCustomerComment;

  /// No description provided for @orderIsReady.
  ///
  /// In ar, this message translates to:
  /// **'الطلب جاهز، المندوب في الطريق إليك الاستلام الطلب'**
  String get orderIsReady;

  /// No description provided for @orderLocationLabel.
  ///
  /// In ar, this message translates to:
  /// **'الموقع :'**
  String get orderLocationLabel;

  /// No description provided for @orderNumberLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الطلب :'**
  String get orderNumberLabel;

  /// No description provided for @orderQuantityLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكمية: {count}'**
  String orderQuantityLabel(Object count);

  /// No description provided for @orderReadyForDelivery.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للتسليم'**
  String get orderReadyForDelivery;

  /// No description provided for @orderReject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get orderReject;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get orderStatusCancelled;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusDelivery.
  ///
  /// In ar, this message translates to:
  /// **'جاري التوصيل'**
  String get orderStatusDelivery;

  /// No description provided for @orderStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orderStatusRejected;

  /// No description provided for @orderStatusReturned.
  ///
  /// In ar, this message translates to:
  /// **'مرتجع'**
  String get orderStatusReturned;

  /// No description provided for @orderSummaryDelivery.
  ///
  /// In ar, this message translates to:
  /// **'التوصيل'**
  String get orderSummaryDelivery;

  /// No description provided for @orderSummarySubtotal.
  ///
  /// In ar, this message translates to:
  /// **'المجموع الفرعي'**
  String get orderSummarySubtotal;

  /// No description provided for @orderSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخص الطلب'**
  String get orderSummaryTitle;

  /// No description provided for @orderSummaryTotal.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلب :'**
  String get orderSummaryTotal;

  /// No description provided for @orderSummaryVat.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي ضريبة القيمة المضافة.'**
  String get orderSummaryVat;

  /// No description provided for @orderTotalLabel.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الطلب :'**
  String get orderTotalLabel;

  /// No description provided for @orderTracking.
  ///
  /// In ar, this message translates to:
  /// **'متابعة الطلب'**
  String get orderTracking;

  /// No description provided for @orderTimelineStatusPending.
  ///
  /// In ar, this message translates to:
  /// **'تم إنشاء الطلب'**
  String get orderTimelineStatusPending;

  /// No description provided for @orderTimelineStatusAccepted.
  ///
  /// In ar, this message translates to:
  /// **'تم القبول'**
  String get orderTimelineStatusAccepted;

  /// No description provided for @orderTimelineStatusPreparing.
  ///
  /// In ar, this message translates to:
  /// **'قيد التحضير'**
  String get orderTimelineStatusPreparing;

  /// No description provided for @orderTimelineStatusReady.
  ///
  /// In ar, this message translates to:
  /// **'جاهز للاستلام'**
  String get orderTimelineStatusReady;

  /// No description provided for @orderTimelineStatusOnTheWay.
  ///
  /// In ar, this message translates to:
  /// **'في الطريق للتوصيل'**
  String get orderTimelineStatusOnTheWay;

  /// No description provided for @orderTimelineStatusDelivered.
  ///
  /// In ar, this message translates to:
  /// **'تم التوصيل'**
  String get orderTimelineStatusDelivered;

  /// No description provided for @orderTimelineStatusRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get orderTimelineStatusRejected;

  /// No description provided for @orderTimelineStatusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغي'**
  String get orderTimelineStatusCancelled;

  /// No description provided for @orderWaitingCourier.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار وصول المندوب...'**
  String get orderWaitingCourier;

  /// No description provided for @ordersEmptyInPreparation.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات قيد التجهيز'**
  String get ordersEmptyInPreparation;

  /// No description provided for @ordersEmptyLog.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات في السجل'**
  String get ordersEmptyLog;

  /// No description provided for @ordersEmptyNew.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد طلبات حاليا'**
  String get ordersEmptyNew;

  /// No description provided for @ordersLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طلباتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.'**
  String get ordersLoadErrorMessage;

  /// No description provided for @ordersLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات'**
  String get ordersLoadErrorTitle;

  /// No description provided for @ordersTabInPreparation.
  ///
  /// In ar, this message translates to:
  /// **'قيد التجهيز'**
  String get ordersTabInPreparation;

  /// No description provided for @ordersTabLog.
  ///
  /// In ar, this message translates to:
  /// **'سجل الطلبات'**
  String get ordersTabLog;

  /// No description provided for @ordersTabNew.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات الجديدة'**
  String get ordersTabNew;

  /// No description provided for @passwordHintConfirm.
  ///
  /// In ar, this message translates to:
  /// **'ادخل تاكيد كلمه المرور هنا'**
  String get passwordHintConfirm;

  /// No description provided for @passwordLabelConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تاكيد كلمة المرور'**
  String get passwordLabelConfirm;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'تاكيد كلمة المرور غير متطابقة مع كلمة المرور'**
  String get passwordMismatch;

  /// No description provided for @passwordRuleCase.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على حروف كبيرة وصغيرة'**
  String get passwordRuleCase;

  /// No description provided for @passwordRuleMatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتي المرور متطابقتين'**
  String get passwordRuleMatch;

  /// No description provided for @passwordRuleMinChars.
  ///
  /// In ar, this message translates to:
  /// **'8 حروف علي الاقل'**
  String get passwordRuleMinChars;

  /// No description provided for @passwordRuleNumber.
  ///
  /// In ar, this message translates to:
  /// **'تحتوي على رقم واحد على الأقل'**
  String get passwordRuleNumber;

  /// No description provided for @privacyPolicyDesc.
  ///
  /// In ar, this message translates to:
  /// **'كيف نحمي ونعالج بياناتك الشخصية'**
  String get privacyPolicyDesc;

  /// No description provided for @privacyPolicyTitle.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicyTitle;

  /// No description provided for @productAvailabilityConflictError.
  ///
  /// In ar, this message translates to:
  /// **'تم تحديث هذا المنتج من مكان آخر، جاري تحديث القائمة...'**
  String get productAvailabilityConflictError;

  /// No description provided for @productAvailabilityUpdateError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحديث حالة التوفر، يرجى المحاولة مرة أخرى.'**
  String get productAvailabilityUpdateError;

  /// No description provided for @productAvailable.
  ///
  /// In ar, this message translates to:
  /// **'متوفر'**
  String get productAvailable;

  /// No description provided for @productNotAvailable.
  ///
  /// In ar, this message translates to:
  /// **'غير متوفر'**
  String get productNotAvailable;

  /// No description provided for @productOutOfStockCannotEnable.
  ///
  /// In ar, this message translates to:
  /// **'هذا المنتج نفذ من المخزون ولا يمكن جعله متوفراً، يرجى إعادة تخزينه أولاً.'**
  String get productOutOfStockCannotEnable;

  /// No description provided for @productsEmptyMessage.
  ///
  /// In ar, this message translates to:
  /// **'عذراً، لم يتم العثور على الكلمة التي أدخلتها، يرجى التحقق مرة أخرى أو البحث باستخدام كلمة رئيسية أخرى.'**
  String get productsEmptyMessage;

  /// No description provided for @productsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'لم يتم العثور على اي منتج'**
  String get productsEmptyTitle;

  /// No description provided for @productsLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل منتجاتك، يرجى التحقق من الاتصال والمحاولة مرة أخرى.'**
  String get productsLoadErrorMessage;

  /// No description provided for @productsLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل المنتجات'**
  String get productsLoadErrorTitle;

  /// No description provided for @productsManagementTitle.
  ///
  /// In ar, this message translates to:
  /// **'أدارة المنتجات'**
  String get productsManagementTitle;

  /// No description provided for @productsSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'البحث عن منتج..'**
  String get productsSearchHint;

  /// No description provided for @requestDeniedConfirm.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get requestDeniedConfirm;

  /// No description provided for @requestDeniedReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل سبب الفرفض الخاص بك هنا بالتفصيل..'**
  String get requestDeniedReasonHint;

  /// No description provided for @requestDeniedReasonTitle.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get requestDeniedReasonTitle;

  /// No description provided for @requestDeniedReversal.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get requestDeniedReversal;

  /// No description provided for @requestDeniedTitle.
  ///
  /// In ar, this message translates to:
  /// **'رفض الطلب'**
  String get requestDeniedTitle;

  /// No description provided for @requestDeniedWarningBody.
  ///
  /// In ar, this message translates to:
  /// **' رفض الطلبات دون سبب هام جداً يخالف شروط الاستخدام و رفض طلبات الشراء المتكررة تعرض حسابك للحظر بالاضافة لخفض تقييم المتجر.'**
  String get requestDeniedWarningBody;

  /// No description provided for @requestDeniedWarningPrefix.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: '**
  String get requestDeniedWarningPrefix;

  /// No description provided for @retryButtonLabel.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retryButtonLabel;

  /// No description provided for @searchResultsFound.
  ///
  /// In ar, this message translates to:
  /// **' تم العثور '**
  String get searchResultsFound;

  /// No description provided for @searchResultsOf.
  ///
  /// In ar, this message translates to:
  /// **'نتائج'**
  String get searchResultsOf;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @storeClosedBody.
  ///
  /// In ar, this message translates to:
  /// **'لن تتمكن من استقبال أي طلبات جديدة من العملاء طالما أن حالة المتجر \"مغلق\". يرجى تفعيل زر \"حالة المتجر\" في الأعلى لتبدأ في استقبال الطلبات فوراً.'**
  String get storeClosedBody;

  /// No description provided for @storeClosedTitle.
  ///
  /// In ar, this message translates to:
  /// **'متجرك مغلق حالياً '**
  String get storeClosedTitle;

  /// No description provided for @storeCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'كود المتجر : {code}'**
  String storeCodeLabel(String code);

  /// No description provided for @storeStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'فعال'**
  String get storeStatusActive;

  /// No description provided for @storeStatusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get storeStatusClosed;

  /// No description provided for @storeStatusTitle.
  ///
  /// In ar, this message translates to:
  /// **'حالة المتجر'**
  String get storeStatusTitle;

  /// No description provided for @suggestionsMessageHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مقترحك أو مرئياتك الخاص بك هنا'**
  String get suggestionsMessageHint;

  /// No description provided for @suggestionsMobileHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقم الجوال الخاص بك هنا'**
  String get suggestionsMobileHint;

  /// No description provided for @suggestionsMobileLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الجوال'**
  String get suggestionsMobileLabel;

  /// No description provided for @suggestionsNameHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الكريم الخاص بك هنا'**
  String get suggestionsNameHint;

  /// No description provided for @suggestionsNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get suggestionsNameLabel;

  /// No description provided for @suggestionsSubmit.
  ///
  /// In ar, this message translates to:
  /// **'تقديم الاقتراح'**
  String get suggestionsSubmit;

  /// No description provided for @suggestionsSubmitFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إرسال رسالتك. يرجى المحاولة مرة أخرى.'**
  String get suggestionsSubmitFailed;

  /// No description provided for @suggestionsSubmitFailedNetwork.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. يرجى التحقق من الشبكة والمحاولة مرة أخرى.'**
  String get suggestionsSubmitFailedNetwork;

  /// No description provided for @suggestionsSubmitSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال رسالتك بنجاح.'**
  String get suggestionsSubmitSuccess;

  /// No description provided for @suggestionsInvalidSaudiMobile.
  ///
  /// In ar, this message translates to:
  /// **'يرجى إدخال رقم جوال سعودي صحيح يبدأ بـ 05 ويتكون من 10 أرقام.'**
  String get suggestionsInvalidSaudiMobile;

  /// No description provided for @suggestionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'المقترحات والشكاوى'**
  String get suggestionsTitle;

  /// No description provided for @suggestionTypeLabel.
  ///
  /// In ar, this message translates to:
  /// **'ماذا تريد أن ترسل؟'**
  String get suggestionTypeLabel;

  /// No description provided for @suggestionTypeSuggestion.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح'**
  String get suggestionTypeSuggestion;

  /// No description provided for @suggestionTypeComplaint.
  ///
  /// In ar, this message translates to:
  /// **'شكوى'**
  String get suggestionTypeComplaint;

  /// No description provided for @mySubmissionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get mySubmissionsTitle;

  /// No description provided for @moreMySubmissionsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع اقتراحاتك وشكاواك'**
  String get moreMySubmissionsSubtitle;

  /// No description provided for @submissionStatusNew.
  ///
  /// In ar, this message translates to:
  /// **'جديد'**
  String get submissionStatusNew;

  /// No description provided for @submissionStatusInReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get submissionStatusInReview;

  /// No description provided for @submissionStatusResolved.
  ///
  /// In ar, this message translates to:
  /// **'تم الحل'**
  String get submissionStatusResolved;

  /// No description provided for @submissionReplyLabel.
  ///
  /// In ar, this message translates to:
  /// **'رد الدعم'**
  String get submissionReplyLabel;

  /// No description provided for @submissionNoReplyYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد رد بعد — سنرد هنا فور توفره.'**
  String get submissionNoReplyYet;

  /// No description provided for @submissionsEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لم تقم بإرسال أي شيء بعد.'**
  String get submissionsEmpty;

  /// No description provided for @submissionsLoadErrorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الطلبات'**
  String get submissionsLoadErrorTitle;

  /// No description provided for @submissionsLoadErrorMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل طلباتك. يرجى التحقق من اتصالك والمحاولة مرة أخرى.'**
  String get submissionsLoadErrorMessage;

  /// No description provided for @submissionDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الطلب'**
  String get submissionDetailsTitle;

  /// No description provided for @submissionReferenceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم المرجعي'**
  String get submissionReferenceLabel;

  /// No description provided for @submissionMessageLabel.
  ///
  /// In ar, this message translates to:
  /// **'رسالتك'**
  String get submissionMessageLabel;

  /// No description provided for @submissionDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الإرسال'**
  String get submissionDateLabel;

  /// No description provided for @termsConditionsDesc.
  ///
  /// In ar, this message translates to:
  /// **'قواعد وضوابط استخدام تطبيق NOW'**
  String get termsConditionsDesc;

  /// No description provided for @termsConditionsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الشروط والأحكام'**
  String get termsConditionsTitle;

  /// No description provided for @ticketCreateNew.
  ///
  /// In ar, this message translates to:
  /// **'فتح تذكرة جديده'**
  String get ticketCreateNew;

  /// No description provided for @ticketNew.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة جديده'**
  String get ticketNew;

  /// No description provided for @ticketNumber.
  ///
  /// In ar, this message translates to:
  /// **'تذكرة رقم {number}#'**
  String ticketNumber(Object number);

  /// No description provided for @verificationChangeEmail.
  ///
  /// In ar, this message translates to:
  /// **'تغير بريدك الالكتروني'**
  String get verificationChangeEmail;

  /// No description provided for @verificationCodeSentTo.
  ///
  /// In ar, this message translates to:
  /// **'تم ارسال رمز  مكون من 5 أرقام على بريدك الالكتروني\n({email})، '**
  String verificationCodeSentTo(String email);

  /// No description provided for @verificationPasteCode.
  ///
  /// In ar, this message translates to:
  /// **'لصق الرمز'**
  String get verificationPasteCode;

  /// No description provided for @verificationResendIn.
  ///
  /// In ar, this message translates to:
  /// **' اعادة الارسال'**
  String get verificationResendIn;

  /// No description provided for @verificationResendQuestion.
  ///
  /// In ar, this message translates to:
  /// **'لم أتلق الرمز'**
  String get verificationResendQuestion;

  /// No description provided for @verificationTitle.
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
