import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Formats a submission timestamp as `yyyy / M / d` in the current locale —
/// shared by the submissions list card and the submission details screen.
String formatSubmissionDate(BuildContext context, DateTime date) {
  final locale = Localizations.localeOf(context).toString();
  return DateFormat('yyyy / M / d', locale).format(date);
}
