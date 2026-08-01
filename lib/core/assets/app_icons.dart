sealed class AppSvgIcons {
  static const String basePath = 'assets/icons/';
  static const String eyeOffPasswordIcon = '${basePath}eye-off.svg';
  static const String eyePasswordIcon = '${basePath}eye.svg';
  static const String lockIcon = '${basePath}lock.svg';
  static const String emailIcon = '${basePath}email.svg';
  static const String clippedLogoIcon = '${basePath}clipped-logo.svg';
  static const String clippedLogoIconArabic =
      '${basePath}clipped-logo-arabic.svg';
  static const String splashLogoIcon = '${basePath}splash_logo.svg';
  static const String splashAnimation = '${basePath}splash.json';
  static const String filterIcon = '${basePath}filter.svg';
  static const String productPlaceholderIcon = '${basePath}product.png';
  static const String inputResetIcon = '${basePath}input_reset.svg';
  static const String inputBackIcon = '${basePath}input_back.svg';
  static const String notFoundIcon = '${basePath}not_found.svg';
  static const String notificationsIcon = '${basePath}notifications.svg';
  static const String storeClosedIcon = '${basePath}store_closed.svg';
  static const String arrowBack = '${basePath}arrow_back.svg';

  /// Trailing arrow glyph on the "Order Details" button.
  static const String orderDetailsArrowIcon = '${basePath}arrow_left.svg';

  /// Saudi Riyal currency symbol, shown ahead of every price figure.
  static const String riyalIcon = '${basePath}riyal.svg';

  // ── "More" screen icons ──────────────────────────────────────────────
  /// Round store-logo placeholder used in the More screen header.
  static const String brandIcon = '${basePath}brand.svg';

  /// Rating star shown inside the rating badge.
  static const String starIcon = '${basePath}star.svg';

  /// Trailing chevron for the More menu rows.
  static const String arrowRightIcon = '${basePath}arrow-right.svg';

  /// Chevrons on the FAQ accordion rows: up when a question is expanded,
  /// down when collapsed. Both are the green vuesax broken glyph.
  static const String arrowUpIcon = '${basePath}arrow-up.svg';
  static const String arrowDownIcon = '${basePath}arrow-down.svg';

  /// Magnifier glyph inside the FAQ search field.
  static const String faqSearchIcon = '${basePath}filter-search.svg';

  /// Leading icons for the More menu rows (each bakes in its own tinted
  /// circular background).
  static const String profileIcon = '${basePath}profile.svg';
  static const String suggestionsIcon = '${basePath}suggestions.svg';
  static const String privacyIcon = '${basePath}privacy.svg';
  static const String termsIcon = '${basePath}terms.svg';
  static const String faqIcon = '${basePath}faq.svg';
  static const String supportTicketIcon = '${basePath}support_tickets.svg';
  static const String languageIcon = '${basePath}language.svg';
  static const String logoutIcon = '${basePath}logout.svg';

  /// Checkmark shown next to the currently-selected language in the
  /// language bottom sheet.
  static const String checkmarkIcon = '${basePath}choosed.svg';

  // ── Suggestions & Complaints form field icons ────────────────────────
  // Each field has a pair: `*Focused` is the dark "filled" variant and
  // `*Unfocused` is the grey "empty" variant. The field swaps between them
  // based on whether it currently holds text.
  static const String _suggestionsPath = '${basePath}suggestions/';
  static const String nameFieldFocusedIcon =
      '${_suggestionsPath}name_focused.svg';
  static const String nameFieldUnfocusedIcon =
      '${_suggestionsPath}name_unfocused.svg';
  static const String phoneFieldFocusedIcon =
      '${_suggestionsPath}phone_focused.svg';
  static const String phoneFieldUnfocusedIcon =
      '${_suggestionsPath}phone_unfocused.svg';
  static const String emailFieldFocusedIcon =
      '${_suggestionsPath}email_focused.svg';
  static const String emailFieldUnfocusedIcon =
      '${_suggestionsPath}email_unfocused.svg';
  static const String suggestionsFieldFocusedIcon =
      '${_suggestionsPath}suggestions_complaints_focused.svg';
  static const String suggestionsFieldUnfocusedIcon =
      '${_suggestionsPath}suggestions_complaints_unfocused.svg';

  /// Glyphs on the two submission-type options. Unlike the field icons these
  /// keep one colour whether or not their option is picked.
  static const String submissionTypeComplaintIcon =
      '${_suggestionsPath}type_complaint.svg';
  static const String submissionTypeSuggestionIcon =
      '${_suggestionsPath}type_suggestion.svg';

  // ── My Submissions icons ─────────────────────────────────────────────
  // Line glyphs from the submissions designs. Each is tinted at the call
  // site, so the colour baked into the asset is irrelevant.
  static const String _submissionsPath = '${basePath}submissions/';

  /// Status glyphs for the counters above the submissions list.
  static const String submissionInReviewIcon =
      '${_submissionsPath}status_in_review.svg';
  static const String submissionResolvedIcon =
      '${_submissionsPath}status_resolved.svg';

  /// Stopwatch: the "new" counter and the type row on the details screen.
  static const String submissionTimerIcon = '${_submissionsPath}timer.svg';

  /// Calendar, in the two sizes the designs use: 20px inside the details
  /// rows' icon tiles, 14px in the card footer.
  static const String submissionCalendarIcon =
      '${_submissionsPath}calendar.svg';
  static const String submissionCalendarSmallIcon =
      '${_submissionsPath}calendar_small.svg';

  /// Hash glyph ahead of a submission's type in the card footer.
  static const String submissionTypeIcon = '${_submissionsPath}hash.svg';

  /// Bulb next to the vendor's own message on the details screen.
  static const String submissionMessageIcon =
      '${_submissionsPath}lamp_charge.svg';

  // ── Help Center / support chat icons ─────────────────────────────────
  /// Send button glyph on the ticket-chat composer.
  static const String sendMessageIcon = '${basePath}send_msg.svg';

  /// Generic person silhouette used for avatar placeholders.
  static const String personIcon = '${basePath}person.svg';

  /// Small green dot overlaid on an avatar to signal the support agent is
  /// online.
  static const String onlineIndicatorIcon = '${basePath}online_indicator.svg';

  // ── "New support ticket" form icons ──────────────────────────────────
  /// Trailing glyph on the free-text fields (title, description).
  static const String ticketWarningFieldIcon = '${basePath}warning-2.svg';

  /// Trailing glyph on the category dropdown.
  static const String ticketCategoryFieldIcon = '${basePath}category-2.svg';

  /// Glyph inside the attachments dropzone.
  static const String ticketUploadIcon = '${basePath}gallery-export.svg';

  // ── Notifications screen icons ───────────────────────────────────────
  // Glyphs on the notification cards' round tiles. Each keeps the colour the
  // design bakes into the asset; the tile behind it carries the matching tint.
  static const String _notificationsPath = '${basePath}notifications/';
  static const String notificationDeliveryIcon =
      '${_notificationsPath}delivery.svg';
  static const String notificationGiftIcon = '${_notificationsPath}gift.svg';
  static const String notificationDiscountIcon =
      '${_notificationsPath}discount.svg';
  static const String notificationMessagesIcon =
      '${_notificationsPath}messages.svg';

  // ── Profile screen icons ─────────────────────────────────────────────
  static const String _profilePath = '${basePath}profile/';
  static const String profileAvatarIcon = '${_profilePath}person.svg';
  static const String profilePickPhotoIcon = '${_profilePath}pick_photo.svg';
  static const String profileUsernameFieldIcon = '${_profilePath}person.svg';
  static const String profileEmailFieldIcon = '${_profilePath}email.svg';
  static const String profilePhoneFieldIcon = '${_profilePath}phone.svg';
  static const String profileCountryFieldIcon = '${_profilePath}country.svg';
  static const String profileCityFieldIcon = '${_profilePath}city.svg';
}
