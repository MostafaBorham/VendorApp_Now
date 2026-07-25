import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_body.dart';

class FakeVendorAuthRepository extends VendorAuthRepository {
  bool shouldThrowOnUpdate = false;

  int updateCallCount = 0;
  final List<bool> updateRequests = [];
  final List<Completer<void>> _pendingUpdates = [];

  /// Each call blocks until its matching completer (in [_pendingUpdates],
  /// in call order) is completed, so the test can control exactly when each
  /// overlapping request resolves and in what order.
  @override
  Future<void> updateStoreStatus(bool isOpen) async {
    updateCallCount++;
    updateRequests.add(isOpen);
    final completer = Completer<void>();
    _pendingUpdates.add(completer);
    await completer.future;
    if (shouldThrowOnUpdate) {
      throw VendorAuthException.server();
    }
  }

  void resolveNextUpdate() {
    _pendingUpdates.removeAt(0).complete();
  }

  @override
  void dispose() {}
}

Widget _buildTestable(FakeVendorAuthRepository repository, {bool? initialIsOpen}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(
      body: OrdersBody(authRepository: repository, initialIsOpen: initialIsOpen),
    ),
  );
}

void main() {
  testWidgets(
    'never fetches the vendor profile itself — it only persists toggles, '
    'seeding its initial state from the parent-supplied initialIsOpen',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: true));
      await tester.pump(const Duration(milliseconds: 50));

      // No profile GET was made — only updateStoreStatus PUTs are tracked at
      // all, and none have happened yet.
      expect(repository.updateCallCount, 0);
    },
  );

  testWidgets(
    'shows a loading state, not a false "Store Closed" view, while '
    'initialIsOpen is still null — regression: the switch used to default to '
    'closed before the vendor profile resolved, briefly asserting a status '
    'that was never confirmed and then flipping to active a moment later, '
    'which looked like the order tabs freshly reloading right after launch',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: null));
      await tester.pump(const Duration(milliseconds: 50));

      // A neutral loading indicator, not the "Your Store Is Currently
      // Closed." empty state — that would assert a status never confirmed.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Your Store Is Currently Closed.'), findsNothing);

      // The "Closed" pill label is still shown (the switch always renders
      // both labels), but muted rather than red — red would claim a
      // confirmed closed status.
      final closedLabel = tester.widget<Text>(find.text('Closed'));
      expect(closedLabel.style?.color, isNot(Colors.red));

      // The switch shouldn't be interactive yet either — there's no
      // confirmed status to toggle from.
      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.child is AnimatedContainer,
      );
      expect(tester.widget<GestureDetector>(switchFinder).onTap, isNull);
    },
  );

  testWidgets(
    'applies initialIsOpen once it arrives after the widget already mounted',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      // Mirrors OrdersScreen still loading the vendor profile: OrdersBody
      // mounts with no value yet...
      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: null));
      await tester.pump(const Duration(milliseconds: 50));

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );

      // ...then the profile fetch resolves and the parent rebuilds with the
      // real value.
      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: true));
      await tester.pump(const Duration(milliseconds: 50));

      // Toggling now starts from "open" (true), so the first tap should
      // request closing it (false).
      await tester.tap(switchFinder.first);
      await tester.pump();
      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateRequests, [false]);
    },
  );

  testWidgets(
    'tapping the store-status switch again while a toggle is in flight is ignored',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: false));
      // A bounded pump, not pumpAndSettle: the tabs beneath OrdersBody make
      // their own real (unmocked) network calls in this test and never
      // truly go idle, which would make pumpAndSettle hang.
      await tester.pump(const Duration(milliseconds: 50));

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );

      // First tap starts a request that never resolves until we tell it to.
      await tester.tap(switchFinder.first);
      await tester.pump();

      // A second (and third) tap while the first is still in flight must not
      // fire additional overlapping requests.
      await tester.tap(switchFinder.first);
      await tester.tap(switchFinder.first);
      await tester.pump();

      expect(repository.updateCallCount, 1);

      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateCallCount, 1);
    },
  );

  testWidgets(
    'once a toggle resolves, a new tap is accepted and sent',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: false));
      // A bounded pump, not pumpAndSettle: the tabs beneath OrdersBody make
      // their own real (unmocked) network calls in this test and never
      // truly go idle, which would make pumpAndSettle hang.
      await tester.pump(const Duration(milliseconds: 50));

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );

      await tester.tap(switchFinder.first);
      await tester.pump();
      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateCallCount, 1);

      await tester.tap(switchFinder.first);
      await tester.pump();
      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateCallCount, 2);
      expect(repository.updateRequests, [true, false]);
    },
  );
}
