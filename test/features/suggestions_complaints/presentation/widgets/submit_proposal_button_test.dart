import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/data/repositories/vendor_complaints_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/entities/vendor_complaints_page.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/screens/suggestions_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/complaint_submission_controller.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/widgets/submission_type_toggle.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/controllers/suggestion_form_controller.dart';

class _FakeVendorComplaintsRepository implements VendorComplaintsRepositoryImpl {
  _FakeVendorComplaintsRepository({
    this.shouldFail = false,
    this.failureMessage,
    this.isTransportFailure = false,
  });

  final bool shouldFail;
  final String? failureMessage;
  final bool isTransportFailure;
  Map<String, String?>? lastPayload;

  @override
  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) async {
    if (shouldFail) {
      throw isTransportFailure
          ? VendorComplaintsException.transportFailure(failureMessage)
          : VendorComplaintsException(failureMessage ?? 'submit failed', 422);
    }

    lastPayload = {
      'name': name,
      'phone': phone,
      'email': email,
      'type': type,
      'message': message,
    };
  }

  @override
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = 20,
  }) async {
    return const VendorComplaintsPage(submissions: [], hasMore: false);
  }

  @override
  void dispose() {}
}

Widget _buildTestable() {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: const SuggestionsScreen(),
  );
}

void main() {
  testWidgets(
    'blocks submit and shows a Saudi mobile validation message for invalid phone',
    (tester) async {
      final repository = _FakeVendorComplaintsRepository();
      final container = ProviderContainer(
        overrides: [
          vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _buildTestable(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
      await tester.enterText(find.byType(TextField).at(1), '05656598');
      await tester.enterText(
        find.byType(TextField).at(2),
        'owner@example.test',
      );
      await tester.enterText(find.byType(TextField).at(3), 'Body message');
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(repository.lastPayload, isNull);
      expect(
        find.text(
          'Please enter a valid Saudi mobile number starting with 05 and containing 10 digits.',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('blocks submit and shows email validation for invalid email', (
    tester,
  ) async {
    final repository = _FakeVendorComplaintsRepository();
    final container = ProviderContainer(
      overrides: [
        vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
      ],
    );
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: _buildTestable()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
    await tester.enterText(find.byType(TextField).at(1), '0500000000');
    await tester.enterText(find.byType(TextField).at(2), 'fhgjujgn');
    await tester.enterText(find.byType(TextField).at(3), 'Body message');
    await tester.pump();

    await tester.tap(find.byType(ElevatedButton));
    await tester.pumpAndSettle();

    expect(repository.lastPayload, isNull);
    expect(find.text('Please enter a valid email'), findsOneWidget);
  });

  testWidgets(
    'submits suggestion type explicitly and clears controllers on success',
    (tester) async {
      final repository = _FakeVendorComplaintsRepository();
      final container = ProviderContainer(
        overrides: [
          vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _buildTestable(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
      await tester.enterText(find.byType(TextField).at(1), '0500000000');
      await tester.enterText(
        find.byType(TextField).at(2),
        'owner@example.test',
      );
      await tester.enterText(find.byType(TextField).at(3), 'Body message');
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(repository.lastPayload?['type'], 'suggestion');
      expect(container.read(suggestionFormProvider).name, isEmpty);
      expect(find.text('Vendor Owner'), findsNothing);
      expect(find.text('0500000000'), findsNothing);
      expect(find.text('owner@example.test'), findsNothing);
      expect(find.text('Body message'), findsNothing);
      expect(
        find.text('Your message has been submitted successfully.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows failure feedback and preserves entered values on submit error',
    (tester) async {
      final repository = _FakeVendorComplaintsRepository(
        shouldFail: true,
        failureMessage: 'The email field must be a valid email address.',
      );
      final container = ProviderContainer(
        overrides: [
          vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _buildTestable(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
      await tester.enterText(find.byType(TextField).at(1), '0500000000');
      await tester.enterText(
        find.byType(TextField).at(2),
        'owner@example.test',
      );
      await tester.enterText(find.byType(TextField).at(3), 'Body message');
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(container.read(suggestionFormProvider).name, 'Vendor Owner');
      expect(find.text('Vendor Owner'), findsOneWidget);
      expect(find.text('0500000000'), findsOneWidget);
      expect(find.text('owner@example.test'), findsOneWidget);
      expect(find.text('Body message'), findsOneWidget);
      expect(
        find.text('The email field must be a valid email address.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'shows the network-specific message, not a raw transport-layer string, '
    'when submitting fails offline',
    (tester) async {
      final repository = _FakeVendorComplaintsRepository(
        shouldFail: true,
        isTransportFailure: true,
        failureMessage: 'Failed host lookup: could not resolve host',
      );
      final container = ProviderContainer(
        overrides: [
          vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _buildTestable(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
      await tester.enterText(find.byType(TextField).at(1), '0500000000');
      await tester.enterText(
        find.byType(TextField).at(2),
        'owner@example.test',
      );
      await tester.enterText(find.byType(TextField).at(3), 'Body message');
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No internet connection. Please check your network and try again.',
        ),
        findsOneWidget,
      );
      // The raw transport-layer string must never reach the vendor.
      expect(
        find.text('Failed host lookup: could not resolve host'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'submits with type=complaint when the vendor picks Complaint before sending',
    (tester) async {
      final repository = _FakeVendorComplaintsRepository();
      final container = ProviderContainer(
        overrides: [
          vendorComplaintsRepositoryProvider.overrideWith((ref) => repository),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: _buildTestable(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.descendant(
          of: find.byType(SubmissionTypeToggle),
          matching: find.text('Complaint'),
        ),
      );
      await tester.pump();

      await tester.enterText(find.byType(TextField).at(0), 'Vendor Owner');
      await tester.enterText(find.byType(TextField).at(1), '0500000000');
      await tester.enterText(
        find.byType(TextField).at(2),
        'owner@example.test',
      );
      await tester.enterText(find.byType(TextField).at(3), 'Body message');
      await tester.pump();

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(repository.lastPayload?['type'], 'complaint');
    },
  );
}
