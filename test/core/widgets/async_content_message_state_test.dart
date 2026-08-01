import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/widgets/faq_results_list.dart';
import 'package:nowdelivery_vendor_app/features/orders/presentation/widgets/orders_tab_views.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/widgets/submissions_error_state.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/widgets/support_tickets_error_state.dart';

Widget _host(Widget child) => MaterialApp(
  locale: const Locale('en'),
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: Scaffold(body: child),
);

void main() {
  group('AsyncContentMessageState configs', () {
    testWidgets('renders title + message + retry when all are provided', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(
          AsyncContentMessageState(
            title: 'A title',
            message: 'A message',
            onRetry: () {},
          ),
        ),
      );

      expect(find.text('A title'), findsOneWidget);
      expect(find.text('A message'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('omits the title but keeps the retry when title is null', (
      tester,
    ) async {
      await tester.pumpWidget(
        _host(AsyncContentMessageState(message: 'Only a message', onRetry: () {})),
      );

      expect(find.text('Only a message'), findsOneWidget);
      expect(find.byType(TextButton), findsOneWidget);
    });

    testWidgets('omits the retry button when onRetry is null', (tester) async {
      await tester.pumpWidget(
        _host(const AsyncContentMessageState(message: 'No retry here')),
      );

      expect(find.text('No retry here'), findsOneWidget);
      expect(find.byType(TextButton), findsNothing);
    });

    testWidgets('uses a custom retry label when provided', (tester) async {
      await tester.pumpWidget(
        _host(
          AsyncContentMessageState(
            message: 'msg',
            onRetry: () {},
            retryLabel: 'Contact support',
          ),
        ),
      );

      expect(find.text('Contact support'), findsOneWidget);
    });
  });

  // Appearance guard for the refactor that routes these four states through
  // AsyncContentMessageState. Baselines are captured before that change; after
  // it, the three unchanged states must match byte-for-byte and only the
  // deliberately-normalised OrderLoadErrorState (regains horizontal padding)
  // may differ.
  group('error/empty state appearance (golden guard)', () {
    testWidgets('submissions error state', (tester) async {
      await tester.pumpWidget(
        _host(SubmissionsErrorState(isNetworkError: false, onRetry: () {})),
      );
      await expectLater(
        find.byType(SubmissionsErrorState),
        matchesGoldenFile('goldens/submissions_error_state.png'),
      );
    });

    testWidgets('support tickets error state', (tester) async {
      await tester.pumpWidget(_host(SupportTicketsErrorState(onRetry: () {})));
      await expectLater(
        find.byType(SupportTicketsErrorState),
        matchesGoldenFile('goldens/support_tickets_error_state.png'),
      );
    });

    testWidgets('faq no-results state', (tester) async {
      await tester.pumpWidget(
        _host(
          FaqResultsList(
            items: const [],
            expandedIndex: null,
            onToggle: (_) {},
            onContactSupport: () {},
          ),
        ),
      );
      await expectLater(
        find.byType(FaqResultsList),
        matchesGoldenFile('goldens/faq_no_results_state.png'),
      );
    });

    testWidgets('order load error state', (tester) async {
      await tester.pumpWidget(_host(OrderLoadErrorState(onRetry: () {})));
      await expectLater(
        find.byType(OrderLoadErrorState),
        matchesGoldenFile('goldens/order_load_error_state.png'),
      );
    });
  });
}
