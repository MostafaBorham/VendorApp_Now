// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get notificationsNavWallet =>
      'Navigating to wallet section… (Financial Notifications)';

  @override
  String get notificationsNavCatalog => 'Navigating to catalog section…';

  @override
  String get notificationsNavViolations => 'Navigating to violations section…';

  @override
  String notificationsSystemAnnouncement(String title) {
    return 'System announcement: $title';
  }

  @override
  String get notificationsNoDetailsPage =>
      'No details page is available for this notification type yet.';

  @override
  String get notificationsDeleteTitle => 'Delete Notification';

  @override
  String get notificationsDeleteMessage =>
      'Are you sure you want to delete this notification? This action cannot be undone.';

  @override
  String get notificationsDeleteConfirm => 'Delete';

  @override
  String get notificationsMarkAllTitle => 'Mark All As Read';

  @override
  String notificationsMarkAllMessage(String count) {
    return 'Mark $count notifications as read. Continue?';
  }

  @override
  String get notificationsMarkAllConfirm => 'Mark All';

  @override
  String get notificationsOpLoadMoreFailed =>
      'Failed to load more notifications.';

  @override
  String get notificationsOpMarkReadFailed =>
      'Failed to mark notification as read.';

  @override
  String get notificationsOpMarkAllFailed =>
      'Failed to mark notifications as read.';

  @override
  String get notificationsOpDeleteFailed => 'Failed to delete notification.';

  @override
  String get notificationsSnackDeleted => 'Notification deleted.';

  @override
  String get notificationsSnackAllMarked => 'All notifications marked as read.';

  @override
  String get notificationsAppBarReadAll => 'Read All';

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterUnread => 'Unread';

  @override
  String get notificationsFilterRead => 'Read';

  @override
  String get notificationsCategoryAll => 'All Categories';

  @override
  String get notificationsCategoryOrders => 'Orders';

  @override
  String get notificationsCategoryWallet => 'Wallet';

  @override
  String get notificationsCategoryAccount => 'Account';

  @override
  String get notificationsCategoryCatalog => 'Catalog';

  @override
  String get notificationsCategoryViolations => 'Violations';

  @override
  String get notificationsCategorySystem => 'System';

  @override
  String get notificationsErrorNetwork =>
      'Could not connect to the internet. Please check your connection and try again.';

  @override
  String get notificationsErrorLoad =>
      'Could not load notifications. Please try again.';

  @override
  String get notificationsEmptyTitle => 'No notifications';

  @override
  String get notificationsEmptySubtitle =>
      'Your notifications will appear here when they arrive.';

  @override
  String get notificationsPrefsTitle => 'Notification Preferences';

  @override
  String get notificationsPrefsSaveFailed => 'Failed to save preferences.';

  @override
  String get notificationsPrefsLoadFailed =>
      'Could not load notification preferences.';

  @override
  String get notificationsPrefsEmptyTitle => 'No preferences';

  @override
  String get notificationsPrefsEmptyMsg =>
      'No notification preferences are currently available.';

  @override
  String get notificationsPrefsDescOrders =>
      'Manage order and delivery notifications.';

  @override
  String get notificationsPrefsDescWallet =>
      'Manage wallet and payment notifications.';

  @override
  String get notificationsPrefsDescAccount =>
      'Manage account and approval notifications.';

  @override
  String get notificationsPrefsDescCatalog =>
      'Manage product and catalog notifications.';

  @override
  String get notificationsPrefsDescViolations =>
      'Manage violation notifications.';

  @override
  String get notificationsPrefsDescSystem =>
      'Manage system and announcement notifications.';

  @override
  String get notificationsChannelPush => 'Push Notifications';

  @override
  String get notificationsChannelEmail => 'Email';

  @override
  String get notificationsChannelSms => 'SMS';

  @override
  String get notificationsChannelPushDesc =>
      'Receive notifications on your device.';

  @override
  String get notificationsChannelEmailDesc => 'Receive updates via email.';

  @override
  String get notificationsChannelSmsDesc => 'Receive alerts via SMS.';

  @override
  String get notificationsActionTrackOrder => 'Track Order';

  @override
  String get notificationsActionShopNow => 'Shop Now';

  @override
  String get notificationsActionReceivePoints => 'Receive Points';

  @override
  String get notificationsActionChatNow => 'Chat Now';

  @override
  String get notificationsActionViewDetails => 'View Details';

  @override
  String get notificationsTimeNow => 'Now';

  @override
  String notificationsTimeMinutesAgo(String count) {
    return '$count min ago';
  }

  @override
  String notificationsTimeHoursAgo(String count) {
    return '$count hr ago';
  }

  @override
  String get notificationsTimeYesterdayShort => 'Yesterday';

  @override
  String get notificationsFbTitleOrderPlaced => 'New Order';

  @override
  String get notificationsFbTitleOrderConfirmed => 'Order Confirmed';

  @override
  String get notificationsFbTitleOrderCancelled => 'Order Cancelled';

  @override
  String get notificationsFbTitleOrderRejected => 'Order Rejected';

  @override
  String get notificationsFbTitleOrderOnTheWay => 'Order On The Way';

  @override
  String get notificationsFbTitleOrderDelivered => 'Order Delivered';

  @override
  String get notificationsFbTitleDeliveryOffered => 'New Delivery Offer';

  @override
  String get notificationsFbTitleDeliveryAssigned => 'Order Assigned';

  @override
  String get notificationsFbTitleDeliveryPickedUp => 'Order Picked Up';

  @override
  String get notificationsFbTitleDeliveryCompleted => 'Delivery Completed';

  @override
  String get notificationsFbTitleWalletCredited => 'Wallet Credited';

  @override
  String get notificationsFbTitleWalletDebited => 'Wallet Debited';

  @override
  String get notificationsFbTitleWalletPayoutProcessed => 'Payout Processed';

  @override
  String get notificationsFbTitleAccountApproved => 'Account Approved';

  @override
  String get notificationsFbTitleAccountRejected => 'Account Rejected';

  @override
  String get notificationsFbTitleAccountSuspended => 'Account Suspended';

  @override
  String get notificationsFbTitleCatalogReviewApproved => 'Product Approved';

  @override
  String get notificationsFbTitleCatalogReviewRejected => 'Product Rejected';

  @override
  String get notificationsFbTitleViolationIssued => 'Violation Issued';

  @override
  String get notificationsFbTitleViolationStatusChanged =>
      'Violation Status Updated';

  @override
  String get notificationsFbTitleSystemAnnouncement => 'System Announcement';

  @override
  String get notificationsFbTitleSupportChatMsgReceived => 'New Message';

  @override
  String get notificationsFbTitleSupportTicketCreated =>
      'Support Ticket Created';

  @override
  String get notificationsFbTitleSupportTicketStatusChanged =>
      'Ticket Status Updated';

  @override
  String get notificationsFbTitleSupportTicketReplyReceived =>
      'New Ticket Reply';

  @override
  String get notificationsFbTitleDefault => 'Notification';

  @override
  String get notificationsFbBodyOrderPlaced =>
      'You have a new order. Please review it as soon as possible.';

  @override
  String get notificationsFbBodyOrderConfirmed =>
      'Your order has been confirmed successfully.';

  @override
  String get notificationsFbBodyOrderCancelled =>
      'The order has been cancelled. Please visit the orders page for more details.';

  @override
  String get notificationsFbBodyOrderRejected =>
      'The order has been rejected. Please check the orders page for more details.';

  @override
  String get notificationsFbBodyOrderOnTheWay =>
      'The order is on its way to you now.';

  @override
  String get notificationsFbBodyOrderDelivered =>
      'The order has been delivered successfully. Thank you for your cooperation.';

  @override
  String get notificationsFbBodyDeliveryOffered =>
      'A new delivery offer is available for you. Tap to view.';

  @override
  String get notificationsFbBodyDeliveryAssigned =>
      'A delivery order has been assigned to you successfully.';

  @override
  String get notificationsFbBodyDeliveryPickedUp =>
      'The order has been picked up from the store successfully.';

  @override
  String get notificationsFbBodyDeliveryCompleted =>
      'Congratulations! The delivery has been completed successfully.';

  @override
  String get notificationsFbBodyWalletCredited =>
      'An amount has been deposited to your wallet successfully.';

  @override
  String get notificationsFbBodyWalletDebited =>
      'An amount has been deducted from your wallet.';

  @override
  String get notificationsFbBodyWalletPayoutProcessed =>
      'Your wallet payout request has been processed.';

  @override
  String get notificationsFbBodyAccountApproved =>
      'Congratulations! Your vendor account has been approved. You can now add your products.';

  @override
  String get notificationsFbBodyAccountRejected =>
      'Unfortunately, your account was not approved. Please review your details and resubmit.';

  @override
  String get notificationsFbBodyAccountSuspended =>
      'Your account has been suspended temporarily. Please check your email for details.';

  @override
  String get notificationsFbBodyCatalogReviewApproved =>
      'The product has been approved and is now available in the catalog.';

  @override
  String get notificationsFbBodyCatalogReviewRejected =>
      'The product was not approved. Please review the rejection reasons.';

  @override
  String get notificationsFbBodyViolationIssued =>
      'A new violation has been issued on your account. Tap for details.';

  @override
  String get notificationsFbBodyViolationStatusChanged =>
      'The violation status has been updated. Tap to view details.';

  @override
  String get notificationsFbBodySystemAnnouncement =>
      'You have a new announcement from the app. Tap for more details.';

  @override
  String get notificationsFbBodySupportTicketCreated =>
      'Your ticket has been created successfully. The support team will contact you shortly.';

  @override
  String get notificationsFbBodySupportTicketStatusChanged =>
      'Your ticket status has been updated. Tap to chat.';

  @override
  String get notificationsFbBodySupportTicketReplyReceived =>
      'You have a new reply on your ticket. Tap to chat.';

  @override
  String get notificationsFbBodySupportChatMsgReceived =>
      'You have a new message from the support team.';

  @override
  String get notificationsFbBodyDefault =>
      'You have a new notification. Tap to view details.';

  @override
  String get attachmentLimitReached =>
      'You can attach up to 5 images per ticket.';

  @override
  String get attachmentOpenFailed =>
      'Unable to open this attachment. Please try again.';

  @override
  String get attachmentPickFailed =>
      'Unable to attach that image. Please try again.';

  @override
  String get attachmentSourceCamera => 'Take a Photo';

  @override
  String get attachmentSourceDocument => 'Choose a Document (PDF)';

  @override
  String get attachmentSourceGallery => 'Choose from Gallery';

  @override
  String get attachmentTooLarge =>
      'This image is too large. Please choose one under 8 MB.';

  @override
  String get attachmentUnsupportedFormat =>
      'This image format isn\'t supported. Please choose a JPEG, PNG, or WEBP image.';

  @override
  String get authPasswordPolicyError =>
      'Password must be at least 8 characters and include both letters and numbers.';

  @override
  String get authTooManyAttemptsError =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonEmailAddressLabel => 'Email Address';

  @override
  String get commonEmailRequired => 'Email is required';

  @override
  String get commonEnterEmailHint => 'Enter Your Email Address Here';

  @override
  String get commonEnterPasswordHint => 'Enter Your Password Here';

  @override
  String get commonHidePassword => 'Hide password';

  @override
  String get commonInvalidEmail => 'Please enter a valid email';

  @override
  String get commonMore => 'More';

  @override
  String get commonOrderDetails => 'Order Details';

  @override
  String get commonPasswordLabel => 'Password';

  @override
  String get commonPasswordMinLength => 'Password must be at least 6 length';

  @override
  String get commonPasswordRequired => 'Password is required';

  @override
  String get commonShowPassword => 'Show password';

  @override
  String get createPasswordSubtitle =>
      'Please Add A Strong Password To Protect Your\nData';

  @override
  String get createPasswordTitle => 'Create A New Password';

  @override
  String get faqContactSupportCta => 'Contact Support';

  @override
  String get faqEmptyMessage =>
      'We haven\'t published any FAQs yet. Please check back later.';

  @override
  String get faqEmptyTitle => 'No FAQs Yet';

  @override
  String get faqLoadErrorMessage =>
      'Unable to load FAQs. Please check your connection and try again.';

  @override
  String get faqLoadErrorTitle => 'Couldn\'t Load FAQs';

  @override
  String get faqNoResultsMessage => 'No questions match your search.';

  @override
  String get faqSearchHint => 'Search for your question..';

  @override
  String get faqServerErrorMessage =>
      'Something went wrong on our end. Please try again shortly.';

  @override
  String get faqSubtitle => 'Learn everything about NOW Delivery';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get forgotPasswordRequestError =>
      'Unable to send the reset code with the provided email.';

  @override
  String get forgotPasswordRequestOtp => 'Request OTP';

  @override
  String get forgotPasswordSubtitle =>
      'The activation verification will be sent to your email';

  @override
  String get forgotPasswordTitle => 'Forgot password';

  @override
  String get helpCenterTitle => 'Help Center';

  @override
  String get helpHeroSubtitle =>
      'Didn\'t Find The Answer You Were Looking For? Contact Our Support Center!';

  @override
  String get helpHeroTitle => 'How Can We Help?';

  @override
  String get helpSupportTicketsDesc =>
      'Follow up on your complaints and inquiries with the support team';

  @override
  String get helpSupportTicketsTitle => 'Support Tickets';

  @override
  String get helpWriteMessageHint => 'Write Your Message Here..';

  @override
  String get invalidVerificationCode =>
      'The verification code is invalid or has expired.';

  @override
  String get languageTitle => 'Language';

  @override
  String get legalContentEmptyMessage =>
      'This document hasn\'t been published yet. Please check back later.';

  @override
  String get legalContentEmptyTitle => 'Nothing Here Yet';

  @override
  String legalContentLastUpdated(String date) {
    return 'Last updated: $date';
  }

  @override
  String get legalContentLoadErrorMessage =>
      'Unable to load this document. Please check your connection and try again.';

  @override
  String get legalContentLoadErrorTitle => 'Couldn\'t Load Document';

  @override
  String get legalContentServerErrorMessage =>
      'Something went wrong on our end. Please try again shortly.';

  @override
  String get loginButton => 'Log in';

  @override
  String get loginForgotPassword => 'Forgot Password?';

  @override
  String get loginInvalidCredentials =>
      'Invalid login details or this account is not a vendor account.';

  @override
  String get loginNetworkError =>
      'Unable to reach the server. Please try again.';

  @override
  String get loginSubtitle =>
      'Please Log In To Activate Your Connection Status And Start Receiving Orders.';

  @override
  String get loginSuspendedError => 'This vendor account has been suspended.';

  @override
  String get loginTitle => 'Log In';

  @override
  String get loginUnexpectedError =>
      'Something went wrong while signing in. Please try again.';

  @override
  String get loginVendorOnlyError =>
      'Only vendor accounts are allowed to sign in to this app.';

  @override
  String get moreHelpCenterSubtitle =>
      'Support Tickets, Privacy Policy - Terms And Conditions';

  @override
  String get moreLanguageSubtitle => 'Control The App Language';

  @override
  String get moreLogout => 'Log Out';

  @override
  String get moreLogoutConfirmMessage =>
      'You will be required to enter your login information again.';

  @override
  String get moreLogoutConfirmTitle => 'Log out?';

  @override
  String get moreLogoutFailedMessage =>
      'Logout couldn\'t reach the server, but you\'ve been signed out on this device.';

  @override
  String get moreLogoutSubtitle =>
      'You Will Be Required To Enter Your Login Information Ag...';

  @override
  String get moreProfileSubtitle => 'Edit Data - Login And Password';

  @override
  String get moreProfileTitle => 'Profile';

  @override
  String get moreSuggestionsSubtitle =>
      'Share Your Ideas & Help Develop The Now Delivery Com...';

  @override
  String get navProducts => 'Products';

  @override
  String get navRequests => 'Requests';

  @override
  String get notificationsFieldSubCategory => 'Sub Category';

  @override
  String get notificationsFieldCategory => 'Category';

  @override
  String get notificationsFieldProduct => 'Product';

  @override
  String get notificationsFieldSku => 'SKU';

  @override
  String get notificationsFieldName => 'Name';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get orderActionErrorMessage =>
      'Something went wrong. Please try again.';

  @override
  String get orderActionErrorMessageNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get orderApprove => 'Approve';

  @override
  String get orderCountdownLabel => 'Time Remaining To Confirm The Order';

  @override
  String get orderCustomerComment => 'Customer Comment';

  @override
  String get orderIsReady =>
      'The order is ready, the courier is on the way to pick it up';

  @override
  String get orderLocationLabel => 'Location: ';

  @override
  String get orderNumberLabel => 'Order Number : ';

  @override
  String orderQuantityLabel(String count) {
    return 'Quantity: $count';
  }

  @override
  String get orderReadyForDelivery => 'Ready For Delivery';

  @override
  String get orderReject => 'Reject';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusDelivery => 'Delivery';

  @override
  String get orderStatusRejected => 'Rejected';

  @override
  String get orderStatusReturned => 'Returned';

  @override
  String get orderSummaryDelivery => 'Delivery';

  @override
  String get orderSummarySubtotal => 'Subtotal';

  @override
  String get orderSummaryTitle => 'Order Summary';

  @override
  String get orderSummaryTotal => 'Total Order';

  @override
  String get orderSummaryVat => 'Total VAT.';

  @override
  String get orderTimelineStatusAccepted => 'Accepted';

  @override
  String get orderTimelineStatusCancelled => 'Cancelled';

  @override
  String get orderTimelineStatusDelivered => 'Delivered';

  @override
  String get orderTimelineStatusOnTheWay => 'Out for delivery';

  @override
  String get orderTimelineStatusPending => 'Order placed';

  @override
  String get orderTimelineStatusPreparing => 'Preparing';

  @override
  String get orderTimelineStatusReady => 'Ready for pickup';

  @override
  String get orderTimelineStatusRejected => 'Rejected';

  @override
  String get orderTotalLabel => 'Total Order:';

  @override
  String get orderTracking => 'Order Tracking';

  @override
  String get orderWaitingCourier => 'Waiting for the courier to arrive...';

  @override
  String get ordersEmptyInPreparation => 'No orders in preparation.';

  @override
  String get ordersEmptyLog => 'No orders logged yet.';

  @override
  String get ordersEmptyNew => 'No new orders right now.';

  @override
  String get ordersLoadErrorMessage =>
      'Unable to load your orders. Please check your connection and try again.';

  @override
  String get ordersLoadErrorTitle => 'Couldn\'t Load Orders';

  @override
  String get ordersTabInPreparation => 'In Preparation';

  @override
  String get ordersTabLog => 'Orders Log';

  @override
  String get ordersTabNew => 'New Orders';

  @override
  String get passwordHintConfirm => 'Enter Your Confirm Password Here';

  @override
  String get passwordLabelConfirm => 'Confirm Password';

  @override
  String get passwordMismatch => 'confirm Password is not match password';

  @override
  String get passwordRuleCase => 'Must Contain Upper And Lower Case Letters';

  @override
  String get passwordRuleMatch => 'The Passwords Must Match';

  @override
  String get passwordRuleMinChars => 'At Least 8 Characters';

  @override
  String get passwordRuleNumber => 'Must Contain At Least One Number';

  @override
  String get privacyPolicyDesc =>
      'How we protect and process your personal data';

  @override
  String get privacyPolicyTitle => 'Privacy Policy';

  @override
  String get productAvailabilityConflictError =>
      'This product was updated elsewhere. Refreshing the list…';

  @override
  String get productAvailabilityUpdateError =>
      'Couldn\'t update availability. Please try again.';

  @override
  String get productAvailable => 'Available';

  @override
  String get productNotAvailable => 'Not Available';

  @override
  String get productOutOfStockCannotEnable =>
      'This product is out of stock and can\'t be marked available. Please restock it first.';

  @override
  String get productsEmptyMessage =>
      'Sorry, the word you entered was not found. Please check again or search using a different keyword.';

  @override
  String get productsEmptyTitle => 'No Product Found';

  @override
  String get productsLoadErrorMessage =>
      'Unable to load your products. Please check your connection and try again.';

  @override
  String get productsLoadErrorTitle => 'Couldn\'t Load Products';

  @override
  String get productsManagementTitle => 'Products Management';

  @override
  String get productsPartialLoadMessage =>
      'Some products could not be loaded. Showing the available results.';

  @override
  String get productsSearchHint => 'Searching For A Product..';

  @override
  String get productsUnnamedProduct => 'Unnamed product';

  @override
  String get profileChangePhoto => 'Change photo';

  @override
  String get profileCityFallback => 'Not set';

  @override
  String get profileCityLabel => 'City';

  @override
  String get profileCountryLabel => 'Country';

  @override
  String get profileCountrySaudiArabia => 'Saudi Arabia';

  @override
  String get profileDiscardButton => 'Discard';

  @override
  String get profileDiscardChangesMessage =>
      'You have unsaved changes that will be lost.';

  @override
  String get profileDiscardChangesTitle => 'Discard changes?';

  @override
  String get profileEditTitle => 'Edit Profile';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileLoadErrorMessage =>
      'Unable to load your profile. Please check your connection and try again.';

  @override
  String get profileLoadErrorTitle => 'Couldn\'t Load Profile';

  @override
  String get profilePhoneLabel => 'Phone Number';

  @override
  String get profilePhotoSourceCamera => 'Take a Photo';

  @override
  String get profilePhotoSourceGallery => 'Choose from Gallery';

  @override
  String get profilePhotoUpdateFailed =>
      'Unable to update your photo. Please try again.';

  @override
  String get profilePhotoUpdateFailedNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get profileSaveButton => 'Save Changes';

  @override
  String get profileSaveFailed =>
      'Unable to save your changes. Please try again.';

  @override
  String get profileSaveFailedNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get profileSaveSuccess => 'Your changes have been saved successfully.';

  @override
  String get profileServerErrorMessage =>
      'Something went wrong on our end. Please try again shortly.';

  @override
  String get profileUsernameLabel => 'Username';

  @override
  String get profileUsernameEnglishLabel => 'Username (English)';

  @override
  String get profileUsernameArabicLabel => 'Username (Arabic)';

  @override
  String get requestDeniedConfirm => 'Denial';

  @override
  String get requestDeniedReasonHint =>
      'Please Enter Your Reason For Denial Here In Detail..';

  @override
  String get requestDeniedReasonTitle => 'Reason for denial';

  @override
  String get requestDeniedReversal => 'Reversal';

  @override
  String get requestDeniedTitle => 'Request Denied';

  @override
  String get requestDeniedWarningBody =>
      'Denying Requests Without A Significant Reason Violates The Terms Of Use, And Repeatedly Denying Purchase Requests May Lead To Account Suspension As Well As A Decrease In Store Rating.';

  @override
  String get requestDeniedWarningPrefix => 'Warning: ';

  @override
  String get retryButtonLabel => 'Retry';

  @override
  String get searchResultsFound => 'Found';

  @override
  String get searchResultsOf => 'Results Of ';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get splashVendorLabel => 'Vendor';

  @override
  String get storeClosedBody =>
      'You Will Not Be Able To Receive Any New Customer Orders While The Store Status Is \"Closed.\" Please Activate The \"Store Status\" Button At The Top To Start Receiving Orders Immediately.';

  @override
  String get storeClosedTitle => 'Your Store Is Currently Closed.';

  @override
  String storeCodeLabel(String code) {
    return 'Store Code: $code';
  }

  @override
  String get storeStatusActive => 'Active';

  @override
  String get storeStatusClosed => 'Closed';

  @override
  String get storeStatusTitle => 'Store Status';

  @override
  String get submissionDateLabel => 'Submitted On';

  @override
  String get submissionDetailsSectionTitle => 'Request Details';

  @override
  String get submissionDetailsTitle => 'Submission Details';

  @override
  String get submissionMessageLabel => 'Your Message';

  @override
  String get submissionNoReplyYet =>
      'No reply yet — we\'ll respond here once we do.';

  @override
  String get submissionReferenceLabel => 'Reference';

  @override
  String get submissionReplyLabel => 'Reply from Support';

  @override
  String get submissionStatusInReview => 'In Review';

  @override
  String get submissionStatusLabel => 'Status';

  @override
  String get submissionStatusNew => 'New';

  @override
  String get submissionStatusResolved => 'Resolved';

  @override
  String get submissionTypeLabel => 'Type';

  @override
  String get submissionsEmpty => 'You haven\'t submitted anything yet.';

  @override
  String get submissionsLoadErrorMessage =>
      'Unable to load your submissions. Please check your connection and try again.';

  @override
  String get submissionsLoadErrorTitle => 'Couldn\'t Load Submissions';

  @override
  String get submissionsLoadMoreFailedMessage =>
      'Couldn\'t load more submissions. Please try again.';

  @override
  String get submissionsSubmitNewCta => 'Submit a Suggestion or Complaint';

  @override
  String get suggestionTypeComplaint => 'Complaint';

  @override
  String get suggestionTypeSuggestion => 'Suggestion';

  @override
  String get suggestionsInvalidSaudiMobile =>
      'Please enter a valid Saudi mobile number starting with 05 and containing 10 digits.';

  @override
  String get suggestionsMessageHint =>
      'Write Your Suggestion Or Your Comments Here';

  @override
  String get suggestionsMobileHint => 'Enter Your Mobile Number Here';

  @override
  String get suggestionsMobileLabel => 'Mobile Number';

  @override
  String get suggestionsNameHint => 'Enter Your Full Name Here';

  @override
  String get suggestionsNameLabel => 'Name';

  @override
  String get suggestionsSubmit => 'Submitting The Proposal';

  @override
  String get suggestionsSubmitFailed =>
      'Unable to submit your message. Please try again.';

  @override
  String get suggestionsSubmitFailedNetwork =>
      'No internet connection. Please check your network and try again.';

  @override
  String get suggestionsSubmitSuccess =>
      'Your message has been submitted successfully.';

  @override
  String get suggestionsTitle => 'Suggestions & Complaints';

  @override
  String get supportTicketsEmpty =>
      'You haven\'t opened any support tickets yet.';

  @override
  String get supportTicketsLoadFailed =>
      'Unable to load support tickets. Please try again.';

  @override
  String get supportTicketsNoResults =>
      'No tickets match your search or filter.';

  @override
  String get supportTicketsOpenAttachmentTooltip => 'Open attachment';

  @override
  String get supportTicketsRemoveAttachmentTooltip => 'Remove attachment';

  @override
  String get supportTicketsSearchHint => 'Search by ticket number or title';

  @override
  String get supportTicketsSendButtonTooltip => 'Send message';

  @override
  String get supportTicketsSendFailed =>
      'Unable to send your message. Please try again.';

  @override
  String get termsConditionsDesc => 'Rules and terms for using the NOW app';

  @override
  String get termsConditionsTitle => 'Terms & Conditions';

  @override
  String get ticketAttachmentsFormatsNote =>
      'Supported image formats: JPEG, PNG, JPG, WEBP\n(Max size 8MB for images, 15MB for PDF files)';

  @override
  String get ticketAttachmentsLabel => 'Attachments and proof';

  @override
  String get ticketAttachmentsUploadCta => 'Tap to upload';

  @override
  String get ticketCategoryBranchesInventory => 'Branches & Inventory';

  @override
  String get ticketCategoryFinancial => 'Financial';

  @override
  String get ticketCategoryHint => 'Choose your section / category here';

  @override
  String get ticketCategoryLabel => 'Section / Category';

  @override
  String get ticketCategoryOrdersAndBanners => 'Orders & Banners';

  @override
  String get ticketCategoryOther => 'Other';

  @override
  String get ticketCategoryTechnical => 'Technical';

  @override
  String get ticketClosedNotice =>
      'This ticket is closed and can no longer receive replies.';

  @override
  String get ticketCreateNew => 'Create New Ticket';

  @override
  String get ticketCreateSubmit => 'Create new ticket';

  @override
  String get ticketDescriptionHint => 'Write your issue description here';

  @override
  String get ticketDescriptionLabel => 'Issue description';

  @override
  String ticketNumber(String number) {
    return 'Ticket Number $number#';
  }

  @override
  String get ticketStatusClosed => 'Closed';

  @override
  String get ticketStatusFilterAll => 'All';

  @override
  String get ticketStatusPending => 'Pending';

  @override
  String get ticketStatusProcessing => 'In Progress';

  @override
  String get ticketStatusUnderReview => 'Under Review';

  @override
  String get ticketTitleHint => 'Enter your issue title here';

  @override
  String get ticketTitleLabel => 'Issue title';

  @override
  String get verificationChangeEmail => 'Change\nYour Email';

  @override
  String verificationCodeSentTo(String email) {
    return 'A 5-Digit Code Has Been Sent To Your Email\n($email), ';
  }

  @override
  String get verificationPasteCode => 'Paste Code';

  @override
  String get verificationResendIn => ' Resend in';

  @override
  String get verificationResendQuestion => 'Didn\'t receive the code? ';

  @override
  String get verificationTitle => 'Verification Code';
}
