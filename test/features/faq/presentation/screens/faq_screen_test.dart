import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/faq.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/application_information.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
import 'package:nowdelivery_vendor_app/features/faq/presentation/screens/faq_screen.dart';
import 'package:nowdelivery_vendor_app/features/application_information/presentation/controllers/application_information_provider.dart';

const _content = ApplicationInformation(
  privacy: LocalizedText(ar: '', en: ''),
  terms: LocalizedText(ar: '', en: ''),
  faqs: [
    Faq(
      id: 1,
      question: LocalizedText(
        ar: 'كيف أتتبع طلبي؟',
        en: 'How do I track my order?',
      ),
      answer: LocalizedText(
        ar: 'يمكنك <strong>تتبع</strong> طلبك من التطبيق.',
        en: 'You can <strong>track</strong> your order from the app.',
      ),
    ),
    Faq(
      id: 2,
      question: LocalizedText(
        ar: 'كيف أتواصل مع الدعم؟',
        en: 'How do I contact support?',
      ),
      answer: LocalizedText(
        ar: 'افتح تذكرة دعم من صفحة المزيد.',
        en: 'Open a support ticket from the More page.',
      ),
    ),
  ],
);

const _emptyContent = ApplicationInformation(
  privacy: LocalizedText(ar: '', en: ''),
  terms: LocalizedText(ar: '', en: ''),
);

Widget _buildTestable({
  required Future<ApplicationInformation> Function() fetch,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [applicationInformationProvider.overrideWith((ref) => fetch())],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const FaqScreen(),
    ),
  );
}

void main() {
  testWidgets('renders every FAQ question fetched from the backend', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _content));
    await tester.pump();

    expect(find.text('How do I track my order?'), findsOneWidget);
    expect(find.text('How do I contact support?'), findsOneWidget);
  });

  testWidgets('renders the Arabic copy when the app locale is Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(fetch: () async => _content, locale: const Locale('ar')),
    );
    await tester.pump();

    expect(find.text('كيف أتتبع طلبي؟'), findsOneWidget);
  });

  testWidgets('strips HTML markup from the answer before displaying it', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _content));
    await tester.pump();

    // The first question is expanded by default.
    expect(find.text('You can track your order from the app.'), findsOneWidget);
  });

  testWidgets('expanding a second question collapses the first', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _content));
    await tester.pump();

    expect(find.text('You can track your order from the app.'), findsOneWidget);

    await tester.tap(find.text('How do I contact support?'));
    await tester.pump();

    expect(find.text('You can track your order from the app.'), findsNothing);
    expect(
      find.text('Open a support ticket from the More page.'),
      findsOneWidget,
    );
  });

  testWidgets('typing in the search field filters to matching questions only', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _content));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'support');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('How do I contact support?'), findsOneWidget);
    expect(find.text('How do I track my order?'), findsNothing);
  });

  testWidgets(
    'the search is case-insensitive: an upper-case query still matches '
    'lower-case content',
    (tester) async {
      await tester.pumpWidget(_buildTestable(fetch: () async => _content));
      await tester.pump();

      await tester.enterText(find.byType(TextField), 'SUPPORT');
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('How do I contact support?'), findsOneWidget);
      expect(find.text('How do I track my order?'), findsNothing);
    },
  );

  testWidgets('a search with no matches shows a "no results" message', (
    tester,
  ) async {
    await tester.pumpWidget(_buildTestable(fetch: () async => _content));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'nonexistent');
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('No questions match your search.'), findsOneWidget);
  });

  testWidgets(
    'an empty faqs list shows a distinct "nothing published yet" state',
    (tester) async {
      await tester.pumpWidget(_buildTestable(fetch: () async => _emptyContent));
      await tester.pump();

      expect(find.text('No FAQs Yet'), findsOneWidget);
    },
  );

  testWidgets(
    'a transport failure (offline/timeout) shows the network-specific message',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          fetch: () async =>
              throw const ApplicationInformationException.transportFailure(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load FAQs"), findsOneWidget);
      expect(
        find.text(
          'Unable to load FAQs. Please check your connection and try again.',
        ),
        findsOneWidget,
      );
      expect(find.text('Retry'), findsOneWidget);
    },
  );

  testWidgets(
    'a 5xx response shows the server-specific message, not the network one',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          fetch: () async => throw const ApplicationInformationException(500),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong on our end. Please try again shortly.'),
        findsOneWidget,
      );
    },
  );

  testWidgets('tapping retry re-fetches the content', (tester) async {
    // Keyed off a flag the test flips, not a call count — Riverpod's own
    // automatic retry-on-error can call a failing future's factory more than
    // once on its own before the widget settles, which would make asserting
    // an exact call count flaky (mirrors legal_document_screen_test.dart's
    // identical retry test).
    var shouldSucceed = false;

    await tester.pumpWidget(
      _buildTestable(
        fetch: () async {
          if (!shouldSucceed) {
            throw const ApplicationInformationException.transportFailure();
          }
          return _content;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsOneWidget);

    shouldSucceed = true;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('How do I track my order?'), findsOneWidget);
  });
}
