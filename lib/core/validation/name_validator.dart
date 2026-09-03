import 'package:flutter/services.dart';

/// The person-name rule: letters of any script (so Arabic names pass) plus
/// spaces — digits and punctuation are dropped as the user types or pastes.
/// Used by the suggestions form's name field.
final List<TextInputFormatter> nameInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L} ]', unicode: true)),
];

/// The store/username rule: like [nameInputFormatters] but also allows digits
/// (of any script), since a store name may legitimately contain numbers
/// (e.g. "Store 24"). Punctuation is still dropped. Used by the edit-profile
/// English/Arabic username fields.
final List<TextInputFormatter> storeNameInputFormatters = [
  FilteringTextInputFormatter.allow(RegExp(r'[\p{L}\p{N} ]', unicode: true)),
];
