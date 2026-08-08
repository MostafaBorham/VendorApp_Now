import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/auth/data/repositories/vendor_auth_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/auth/domain/exceptions/vendor_auth_exception.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_body.dart';

class FakeVendorAuthRepository extends VendorAuthRepositoryImpl {
  bool shouldThrowOnUpdate = false;

  int updateCallCount = 0;
  final List<bool> updateRequests = [];
  final List<Completer<void>> _pendingUpdates = [];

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

Widget _buildTestable(
  FakeVendorAuthRepository repository, {
  bool? initialIsOpen,
  bool isStoreStatusLoading = false,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: ProviderScope(
      child: Scaffold(
        body: OrdersBody(
          authRepository: repository,
          initialIsOpen: initialIsOpen,
          isStoreStatusLoading: isStoreStatusLoading,
        ),
      ),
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

      expect(repository.updateCallCount, 0);
    },
  );

  testWidgets('shows a loading state, not a false "Store Closed" view, while '
      'initialIsOpen is still null — regression: the switch used to default to '
      'closed before the vendor profile resolved, briefly asserting a status '
      'that was never confirmed and then flipping to active a moment later, '
      'which looked like the order tabs freshly reloading right after launch', (
    tester,
  ) async {
    final repository = FakeVendorAuthRepository();

    await tester.pumpWidget(
      _buildTestable(
        repository,
        initialIsOpen: null,
        isStoreStatusLoading: true,
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Your Store Is Currently Closed.'), findsNothing);

    final closedLabel = tester.widget<Text>(find.text('Closed'));
    expect(closedLabel.style?.color, isNot(Colors.red));

    final switchFinder = find.byWidgetPredicate(
      (widget) =>
          widget is GestureDetector && widget.child is AnimatedContainer,
    );
    expect(tester.widget<GestureDetector>(switchFinder).onTap, isNull);
  });

  testWidgets(
    'applies initialIsOpen once it arrives after the widget already mounted',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository,
          initialIsOpen: null,
          isStoreStatusLoading: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );

      await tester.pumpWidget(
        _buildTestable(
          repository,
          initialIsOpen: true,
          isStoreStatusLoading: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      await tester.tap(switchFinder.first);
      await tester.pump();
      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateRequests, [false]);
    },
  );

  testWidgets(
    'stops showing the startup spinner once profile loading is over even if '
    'the initial store-status value is still unavailable',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(
        _buildTestable(
          repository,
          initialIsOpen: null,
          isStoreStatusLoading: false,
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(CircularProgressIndicator), findsNothing);

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );
      expect(switchFinder, findsWidgets);
    },
  );

  testWidgets(
    'tapping the store-status switch again while a toggle is in flight is ignored',
    (tester) async {
      final repository = FakeVendorAuthRepository();

      await tester.pumpWidget(_buildTestable(repository, initialIsOpen: false));

      await tester.pump(const Duration(milliseconds: 50));

      final switchFinder = find.byWidgetPredicate(
        (widget) => widget is GestureDetector && widget.onTap != null,
      );

      await tester.tap(switchFinder.first);
      await tester.pump();
      await tester.tap(switchFinder.first);
      await tester.tap(switchFinder.first);
      await tester.pump();

      expect(repository.updateCallCount, 1);

      repository.resolveNextUpdate();
      await tester.pump(const Duration(milliseconds: 250));

      expect(repository.updateCallCount, 1);
    },
  );

  testWidgets('once a toggle resolves, a new tap is accepted and sent', (
    tester,
  ) async {
    final repository = FakeVendorAuthRepository();

    await tester.pumpWidget(_buildTestable(repository, initialIsOpen: false));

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
  });
}
