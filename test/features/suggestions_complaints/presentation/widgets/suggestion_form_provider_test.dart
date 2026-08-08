import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_submission_type.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/suggestion_form_controller.dart';

void main() {
  group('SuggestionForm defaults', () {
    test('defaults to the suggestion type and empty fields', () {
      const form = SuggestionForm();

      expect(form.type, ComplaintSubmissionType.suggestion);
      expect(form.name, isEmpty);
      expect(form.isComplete, isFalse);
    });
  });

  group('SuggestionForm.isComplete', () {
    test('false until every field holds text', () {
      const form = SuggestionForm(
        name: 'A',
        mobile: '0500000000',
        email: 'a@b.com',
      );
      expect(form.isComplete, isFalse);
    });

    test('true once every field holds text', () {
      const form = SuggestionForm(
        name: 'A',
        mobile: '0500000000',
        email: 'a@b.com',
        message: 'Body',
      );
      expect(form.isComplete, isTrue);
    });

    test('whitespace-only fields do not count as filled', () {
      const form = SuggestionForm(
        name: '   ',
        mobile: '0500000000',
        email: 'a@b.com',
        message: 'Body',
      );
      expect(form.isComplete, isFalse);
    });
  });

  group('SuggestionForm.hasValidSaudiMobile', () {
    test('accepts a clean 05XXXXXXXX number', () {
      expect(
        const SuggestionForm(mobile: '0500000000').hasValidSaudiMobile,
        isTrue,
      );
    });

    test('strips spaces/dashes before validating — matching the backend\'s own '
        'leniency for formatting characters', () {
      expect(
        const SuggestionForm(mobile: '050 000 0000').hasValidSaudiMobile,
        isTrue,
      );
      expect(
        const SuggestionForm(mobile: '05-0000-0000').hasValidSaudiMobile,
        isTrue,
      );
      expect(
        const SuggestionForm(mobile: '(050) 0000000').hasValidSaudiMobile,
        isTrue,
      );
    });

    test('rejects a number not starting with 05', () {
      expect(
        const SuggestionForm(mobile: '0400000000').hasValidSaudiMobile,
        isFalse,
      );
    });

    test('rejects a number with the wrong digit count', () {
      expect(
        const SuggestionForm(mobile: '05000000').hasValidSaudiMobile,
        isFalse,
      );
      expect(
        const SuggestionForm(mobile: '050000000000').hasValidSaudiMobile,
        isFalse,
      );
    });
  });

  group('SuggestionForm.hasValidEmail', () {
    test('accepts a well-formed email', () {
      expect(
        const SuggestionForm(email: 'owner@example.test').hasValidEmail,
        isTrue,
      );
    });

    test('rejects a malformed email', () {
      expect(
        const SuggestionForm(email: 'not-an-email').hasValidEmail,
        isFalse,
      );
    });
  });

  group('SuggestionFormNotifier', () {
    test('setType updates only the type field', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(suggestionFormProvider.notifier);
      notifier.setName('Keep me');

      notifier.setType(ComplaintSubmissionType.complaint);

      expect(
        container.read(suggestionFormProvider).type,
        ComplaintSubmissionType.complaint,
      );
      expect(container.read(suggestionFormProvider).name, 'Keep me');
    });

    test('reset clears every field back to defaults, including type', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final notifier = container.read(suggestionFormProvider.notifier);
      notifier.setType(ComplaintSubmissionType.complaint);
      notifier.setName('A');
      notifier.setMobile('0500000000');
      notifier.setEmail('a@b.com');
      notifier.setMessage('Body');

      notifier.reset();

      final form = container.read(suggestionFormProvider);
      expect(form.type, ComplaintSubmissionType.suggestion);
      expect(form.name, isEmpty);
      expect(form.isComplete, isFalse);
    });

    test(
      'controllers mirror provider resets without manual field clearing',
      () {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final notifier = container.read(suggestionFormProvider.notifier);
        final controller = container.read(suggestionFormControllerProvider);

        controller.nameController.text = 'Vendor';
        controller.mobileController.text = '0500000000';
        controller.emailController.text = 'owner@example.test';
        controller.messageController.text = 'Body';
        notifier.setName(controller.nameController.text);
        notifier.setMobile(controller.mobileController.text);
        notifier.setEmail(controller.emailController.text);
        notifier.setMessage(controller.messageController.text);

        notifier.reset();

        expect(controller.nameController.text, isEmpty);
        expect(controller.mobileController.text, isEmpty);
        expect(controller.emailController.text, isEmpty);
        expect(controller.messageController.text, isEmpty);
      },
    );
  });
}
