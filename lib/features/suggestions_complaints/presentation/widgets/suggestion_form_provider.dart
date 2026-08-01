import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/validation/email_validator.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../../domain/constants/complaint_submission_type.dart';

class SuggestionForm {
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

  bool get isComplete =>
      name.trim().isNotEmpty &&
      mobile.trim().isNotEmpty &&
      email.trim().isNotEmpty &&
      message.trim().isNotEmpty;

  bool get hasValidSaudiMobile => SaudiPhoneNumber.isValid(mobile);

  bool get hasValidEmail => isValidEmail(email.trim());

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

class SuggestionFormController extends ChangeNotifier {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController messageController = TextEditingController();

  void syncFromForm(SuggestionForm form) {
    _syncController(nameController, form.name);
    _syncController(mobileController, form.mobile);
    _syncController(emailController, form.email);
    _syncController(messageController, form.message);
  }

  void _syncController(TextEditingController controller, String value) {
    if (controller.text == value) {
      return;
    }
    controller.value = controller.value.copyWith(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
      composing: TextRange.empty,
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    messageController.dispose();
    super.dispose();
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

final suggestionFormControllerProvider =
    Provider.autoDispose<SuggestionFormController>((ref) {
      final controller = SuggestionFormController();
      controller.syncFromForm(ref.read(suggestionFormProvider));
      ref.listen<SuggestionForm>(suggestionFormProvider, (previous, next) {
        controller.syncFromForm(next);
      });
      ref.onDispose(controller.dispose);
      return controller;
    });
