import 'package:flutter/services.dart';

/// The single name rule for the whole app: letters of any script (so Arabic
/// names pass) plus spaces — digits and punctuation are dropped as the user
/// types or pastes. Shared by the suggestions form's name field and the
/// edit-profile username field so the two never disagree.
final List<TextInputFormatter> nameInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L} ]', unicode: true)),
];
