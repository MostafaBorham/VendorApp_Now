import 'package:flutter/material.dart';

class AppColors {
  const AppColors._();

  static const Color primaryGreen = Color(0xFF229360);
  static const Color primary500Main = Color(0xFF4BB749);

  /// Darker shade of [primary500Main] used for inline text links such as the
  /// "forgot password?" action.
  static const Color primary600 = Color(0xFF41A03F);
  static const Color secondaryLime = Color(0xFFFDEE17);
  static const Color headerText = Color(0xFFFCFCFC);
  static const Color error = Colors.red;
  static const Color notAvailColor = Color(0xffB91828);

  /// Vivid rose-red for destructive confirmations (e.g. the "Denial" button
  /// and warning text on the request-denied sheet).
  static const Color danger = Color(0xFFE12E48);
  static const Color surface = Color(0xFFF4F4F4);
  static const Color white = Colors.white;
  static const Color black = Color(0xFF030303);
  static const Color neutral1000 = Color(0xFF303030);
  static const Color neutral1200 = Color(0xFF030303);
  static const Color neutral1300 = Color(0xFF272727);
  static const Color neutral400 = Color(0xFFB8B8B8);
  static const Color neutral300 = Color(0xFFCFCFCF);
  static const Color neutral500 = Color(0xFFA3A3A3);
  static const Color neutral600 = Color(0xFF8B8B8B);
  static const Color grey = Color(0xFFC5C5C5);

  /// A darker muted gray than [neutral400]/[neutral600] — ~4.5:1 contrast
  /// against a white background, meeting the WCAG AA minimum for normal-size
  /// text. Use this (not neutral400/600) for any small/regular-weight text
  /// on a white/near-white surface that needs to stay readable, such as menu
  /// subtitles or form field labels.
  static const Color neutral700 = Color(0xFF767676);
  static const Color neutral200 = Color(0xFFE5E5E5);
  static const Color neutral100 = Color(0xFFFCFCFC);
  static const Color mutedText = Color(0xFFC9C9C9);
  static const Color warning = Color(0xFFF0B316);
  static const Color color_1ED29C = Color(0xFF1ED29C);
  static const Color buttonDisabled = Color(0xFFCFCFCF);
  static const Color buttonDisabledForeground = Color(0xFFF5F5F5);
  static const Color buttonEnabled = Color(0xFF229360);
  static const Color buttonGradientStart = Color(0xFFA5CF27);
  static const Color green = Color(0xFF114F35);
  static const Color buttonGradientEnd = Color(0xFF57BB46);
  static const Color otpActiveFill = Color(0xFFF1F8EB);

  /// Light pink track shown behind the availability switch when a product
  /// is marked as "Not Available".
  static const Color errorLight = Color(0xFFFCE4E6);

  /// Pale green surface used to highlight cards on a white background,
  /// such as the store status card on the orders screen.
  static const Color surfaceGreenLight = Color(0xFFF1F8EB);

  /// Subtle left→right gradient used behind the secondary "Order Details"
  /// button on the order cards.
  static const Color orderDetailsStart = Color(0xFFF4FAEC);
  static const Color orderDetailsEnd = Color(0xFFE7F2DA);

  /// 10% tint of [primary500Main] — the hairline ring around the profile
  /// avatar and the divider line above the profile card/form.
  static const Color primaryAlpha10 = Color(0x1A4BB749);

  /// Dark mustard used for the "in review" status text, dot and card stripe.
  /// Paired with [yellowAlpha10] — a 10% tint of the brighter #FFD008 the
  /// design fills the badge with.
  static const Color yellow500 = Color(0xFF907500);
  static const Color yellowAlpha10 = Color(0x1AFFD008);

  /// 10% tint of [color_1ED29C], behind the "resolved" status badge.
  static const Color greenAlpha10 = Color(0x1A1ED29C);

  /// System blue the ticket designs use for the "processing" status, with the
  /// 15% tint that fills its badge.
  static const Color blue500 = Color(0xFF007AFF);
  static const Color blueAlpha15 = Color(0x26007AFF);

  /// 10% tint of [neutral1200], behind the "closed" ticket status badge.
  static const Color neutralAlpha10 = Color(0x1A030303);

  /// Near-black with a blue cast — section headings on the submission
  /// details screen.
  static const Color baseBlack = Color(0xFF1D2035);

  /// Violet the notifications design uses for a card's action link, matched by
  /// the gift glyph on its cards. Paired with [purpleAlpha10] behind the glyph.
  static const Color accentPurple = Color(0xFF7643F8);
  static const Color purpleAlpha10 = Color(0x1A7643F8);

  /// Warm amber tint behind the delivery and discount glyphs on the
  /// notification cards.
  static const Color secondary100 = Color(0xFFFEF2C7);
}
