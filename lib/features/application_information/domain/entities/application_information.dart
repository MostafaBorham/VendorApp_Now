import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';

import 'faq.dart';

/// The vendor app's Privacy Policy, Terms & Conditions, and FAQ content, as
/// published by the backend's Application Information module.
class ApplicationInformation {
  const ApplicationInformation({
    required this.privacy,
    required this.terms,
    this.faqs = const [],
  });

  final LocalizedText privacy;
  final LocalizedText terms;
  final List<Faq> faqs;
}
