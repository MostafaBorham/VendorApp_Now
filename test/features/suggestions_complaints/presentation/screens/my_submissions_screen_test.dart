import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/entities/vendor_complaint.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/entities/vendor_complaints_page.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/data/repositories/vendor_complaints_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_status.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_submission_type.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/exceptions/vendor_complaints_exception.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/screens/my_submissions_screen.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/screens/submission_details_screen.dart';
import 'package:skeletonizer/skeletonizer.dart';

VendorComplaint _submission(
  String reference, {
  ComplaintStatus status = ComplaintStatus.newSubmission,
  String? adminNote,
}) {
  return VendorComplaint(
    id: reference.hashCode,
    reference: reference,
    type: ComplaintSubmissionType.suggestion,
    message: 'Message for $reference',
    status: status,
    adminNote: adminNote,
    createdAt: DateTime(2026, 1, 1),
  );
}

class FakeVendorComplaintsRepository implements VendorComplaintsRepositoryImpl {
  List<VendorComplaint> firstPage = [];
  Map<int, List<VendorComplaint>> extraPages = {};
  bool hasMoreAfterFirstPage = false;
  bool shouldThrowOnFetch = false;
  bool shouldThrowNetworkError = false;

  int fetchCallCount = 0;
  final List<int> requestedPages = [];

  /// When set, [fetchMySubmissionsPage] blocks until this completes, so a
  /// test can inspect the mid-load (skeleton) state.
  Completer<void>? fetchGate;

  @override
  Future<VendorComplaintsPage> fetchMySubmissionsPage({
    required int page,
    int perPage = 20,
  }) async {
    fetchCallCount++;
    requestedPages.add(page);
    if (fetchGate != null) {
      await fetchGate!.future;
    }
    if (shouldThrowNetworkError) {
      throw const VendorComplaintsException.transportFailure();
    }
    if (shouldThrowOnFetch) {
      throw const VendorComplaintsException();
    }

    if (page == 1) {
      return VendorComplaintsPage(
        submissions: firstPage,
        hasMore: hasMoreAfterFirstPage,
      );
    }

    final pageItems = extraPages[page] ?? const <VendorComplaint>[];
    return VendorComplaintsPage(
      submissions: pageItems,
      hasMore: extraPages.containsKey(page + 1),
    );
  }

  @override
  Future<void> submit({
    required String name,
    required String phone,
    required String email,
    required String type,
    required String message,
  }) async {}

  @override
  void dispose() {}
}

Finder _referenceShowing(String reference) => find.text(reference);

Widget _buildTestable(FakeVendorComplaintsRepository repository) {
  // The injected repository only covers the data dependency; the screen also
  // does ref.listen(complaintSubmissionProvider), so it still needs a scope.
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: MySubmissionsScreen(repository: repository),
    ),
  );
}

void main() {
  testWidgets(
    'shows a skeletonized placeholder list while the initial load is in '
    'flight, replaced by the real data once it resolves',
    (tester) async {
      final repository = FakeVendorComplaintsRepository()
        ..firstPage = [_submission('CMP-00001')]
        ..fetchGate = Completer<void>();

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pump();

      expect(
        tester
            .widget<SkeletonizerScope>(find.byType(SkeletonizerScope))
            .enabled,
        isTrue,
      );

      repository.fetchGate!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(SkeletonizerScope), findsNothing);
      expect(_referenceShowing('CMP-00001'), findsOneWidget);
    },
  );

  testWidgets('fetches and shows past submissions on initial load', (
    tester,
  ) async {
    final repository = FakeVendorComplaintsRepository()
      ..firstPage = [_submission('CMP-00001'), _submission('CMP-00002')];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(_referenceShowing('CMP-00001'), findsOneWidget);
    expect(_referenceShowing('CMP-00002'), findsOneWidget);
    expect(repository.fetchCallCount, 1);
  });

  testWidgets('shows the empty state when there are no past submissions', (
    tester,
  ) async {
    final repository = FakeVendorComplaintsRepository();

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    expect(find.text("You haven't submitted anything yet."), findsOneWidget);
  });

  testWidgets(
    'shows an error state with retry when the fetch fails, and retry re-fetches',
    (tester) async {
      final repository = FakeVendorComplaintsRepository()
        ..shouldThrowOnFetch = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load Submissions"), findsOneWidget);

      repository.shouldThrowOnFetch = false;
      repository.firstPage = [_submission('CMP-00001')];
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(_referenceShowing('CMP-00001'), findsOneWidget);
      expect(repository.fetchCallCount, 2);
    },
  );

  testWidgets(
    'shows the network-specific message for a transport failure, not the generic one',
    (tester) async {
      final repository = FakeVendorComplaintsRepository()
        ..shouldThrowNetworkError = true;

      await tester.pumpWidget(_buildTestable(repository));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'No internet connection. Please check your network and try again.',
        ),
        findsOneWidget,
      );
      expect(
        find.text(
          'Unable to load your submissions. Please check your connection and try again.',
        ),
        findsNothing,
      );
    },
  );

  testWidgets('tapping a submission opens its details screen', (tester) async {
    final repository = FakeVendorComplaintsRepository()
      ..firstPage = [
        _submission(
          'CMP-00001',
          status: ComplaintStatus.resolved,
          adminNote: 'All set now.',
        ),
      ];

    await tester.pumpWidget(_buildTestable(repository));
    await tester.pumpAndSettle();

    await tester.tap(_referenceShowing('CMP-00001'));
    await tester.pumpAndSettle();

    expect(find.byType(SubmissionDetailsScreen), findsOneWidget);
    expect(find.text('Message for CMP-00001'), findsOneWidget);
    expect(find.text('All set now.'), findsOneWidget);
  });

  group('pagination (the history only ever grows, so it pages on demand)', () {
    testWidgets(
      'loads the next page only once the vendor scrolls near the bottom',
      (tester) async {
        final firstPage = List.generate(10, (i) => _submission('CMP-000$i'));
        final repository = FakeVendorComplaintsRepository()
          ..firstPage = firstPage
          ..hasMoreAfterFirstPage = true
          ..extraPages = {
            2: [_submission('CMP-EXTRA')],
          };

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        expect(repository.requestedPages, [1]);
        expect(_referenceShowing('CMP-EXTRA'), findsNothing);

        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();

        expect(repository.requestedPages, [1, 2]);
        expect(_referenceShowing('CMP-EXTRA'), findsOneWidget);
      },
    );

    testWidgets(
      'never requests another page once the backend reports none left',
      (tester) async {
        final firstPage = List.generate(10, (i) => _submission('CMP-000$i'));
        final repository = FakeVendorComplaintsRepository()
          ..firstPage = firstPage
          ..hasMoreAfterFirstPage = false;

        await tester.pumpWidget(_buildTestable(repository));
        await tester.pumpAndSettle();

        await tester.fling(find.byType(ListView), const Offset(0, -3000), 3000);
        await tester.pumpAndSettle();

        expect(repository.requestedPages, [1]);
      },
    );
  });
}
