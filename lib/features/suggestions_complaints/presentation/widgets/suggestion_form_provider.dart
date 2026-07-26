import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/constants/complaint_submission_type.dart';

class SuggestionForm {
  static final RegExp _saudiMobileRegex = RegExp(r'^05\d{8}$');
  static final RegExp _emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static final RegExp _nonDigits = RegExp(r'\D+');

  const SuggestionForm({
    this.type = vendorDefaultSubmissionType,
    this.name = '',
    this.mobile = '',
    this.email = '',
    this.message = '',
  });

  final ComplaintSubmissionType type;

  final String name;
  final String mobile;
  final String email;
  final String message;

  /// The submit button is enabled only once every field holds text.
  bool get isComplete =>
      name.trim().isNotEmpty &&
      mobile.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      message.trim().isNotEmpty;

  bool get hasValidSaudiMobile =>
      _saudiMobileRegex.hasMatch(mobile.trim().replaceAll(_nonDigits, ''));

  bool get hasValidEmail => _emailRegex.hasMatch(email.trim());

  SuggestionForm copyWith({
    ComplaintSubmissionType? type,
    String? name,
    String? mobile,
    String? email,
    String? message,
  }) {
    return SuggestionForm(
      type: type ?? this.type,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      message: message ?? this.message,
    );
  }
}

class SuggestionFormNotifier extends Notifier<SuggestionForm> {
  @override
  SuggestionForm build() => const SuggestionForm();

  void setType(ComplaintSubmissionType value) =>
      state = state.copyWith(type: value);
  void setName(String value) => state = state.copyWith(name: value);
  void setMobile(String value) => state = state.copyWith(mobile: value);
  void setEmail(String value) => state = state.copyWith(email: value);
  void setMessage(String value) => state = state.copyWith(message: value);

  void reset() => state = const SuggestionForm();
}

final suggestionFormProvider =
    NotifierProvider.autoDispose<SuggestionFormNotifier, SuggestionForm>(
      SuggestionFormNotifier.new,
    );

final suggestionNameControllerProvider =
    Provider.autoDispose<TextEditingController>((ref) {
      final controller = TextEditingController();
      ref.onDispose(controller.dispose);
      return controller;
    });

final suggestionMobileControllerProvider =
    Provider.autoDispose<TextEditingController>((ref) {
      final controller = TextEditingController();
      ref.onDispose(controller.dispose);
      return controller;
    });

final suggestionEmailControllerProvider =
    Provider.autoDispose<TextEditingController>((ref) {
      final controller = TextEditingController();
      ref.onDispose(controller.dispose);
      return controller;
    });

final suggestionMessageControllerProvider =
    Provider.autoDispose<TextEditingController>((ref) {
      final controller = TextEditingController();
      ref.onDispose(controller.dispose);
      return controller;
    });
