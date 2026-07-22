import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/help_center/domain/exceptions/legal_content_exception.dart';
import 'package:nowdelivery_vendor_app/features/help_center/presentation/pages/legal_document_screen.dart';
import 'package:nowdelivery_vendor_app/features/help_center/presentation/providers/legal_content_provider.dart';

const _content = LegalDocumentContent(
  privacy: LocalizedText(ar: 'محتوى الخصوصية', en: 'Privacy body text'),
  terms: LocalizedText(ar: 'محتوى الشروط', en: 'Terms body text'),
);

const _emptyContent = LegalDocumentContent(
  privacy: LocalizedText(ar: '', en: ''),
  terms: LocalizedText(ar: 'محتوى الشروط', en: 'Terms body text'),
);

Widget _buildTestable({
  required LegalDocumentKind kind,
  required Future<LegalDocumentContent> Function() fetch,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [legalContentProvider.overrideWith((ref) => fetch())],
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: LegalDocumentScreen(title: 'Privacy Policy', kind: kind),
    ),
  );
}

void main() {
  testWidgets(
    'renders the fetched content for the requested document kind, in the '
    "current locale — not the other document's content",
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async => _content,
        ),
      );
      await tester.pump();

      expect(find.text('Privacy body text'), findsOneWidget);
      expect(find.text('Terms body text'), findsNothing);
    },
  );

  testWidgets(
    'renders the Arabic copy when the app locale is Arabic',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.terms,
          fetch: () async => _content,
          locale: const Locale('ar'),
        ),
      );
      await tester.pump();

      expect(find.text('محتوى الشروط'), findsOneWidget);
    },
  );

  testWidgets(
    'a transport failure (offline/timeout) shows the network-specific '
    'message, not a generic one',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async => throw const LegalContentException.transportFailure(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("Couldn't Load Document"), findsOneWidget);
      expect(
        find.text('Unable to load this document. Please check your connection and try again.'),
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
          kind: LegalDocumentKind.privacy,
          fetch: () async => throw const LegalContentException(500),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong on our end. Please try again shortly.'),
        findsOneWidget,
      );
      expect(
        find.text('Unable to load this document. Please check your connection and try again.'),
        findsNothing,
      );
    },
  );

  testWidgets(
    'content that fetched successfully but is empty for the requested '
    "locale shows a distinct \"nothing published yet\" state, not the "
    'generic load-error state',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async => _emptyContent,
        ),
      );
      await tester.pump();

      expect(find.text('Nothing Here Yet'), findsOneWidget);
      expect(find.text("Couldn't Load Document"), findsNothing);
    },
  );

  testWidgets('tapping retry re-fetches the content', (tester) async {
    // Keyed off a flag the test flips, not a call count — Riverpod's own
    // automatic retry-on-error can call a failing future's factory more than
    // once on its own before the widget settles, which would make asserting
    // an exact call count flaky.
    var shouldSucceed = false;

    await tester.pumpWidget(
      _buildTestable(
        kind: LegalDocumentKind.privacy,
        fetch: () async {
          if (!shouldSucceed) {
            throw const LegalContentException.transportFailure();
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

    expect(find.text('Privacy body text'), findsOneWidget);
  });

  testWidgets(
    'pulling to refresh while content is already showing re-fetches it — '
    'there used to be no way to refresh short of leaving and re-entering '
    'the screen',
    (tester) async {
      var callCount = 0;

      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async {
            callCount++;
            return callCount == 1
                ? _content
                : const LegalDocumentContent(
                    privacy: LocalizedText(ar: '', en: 'Refreshed body text'),
                    terms: LocalizedText(ar: '', en: ''),
                  );
          },
        ),
      );
      await tester.pump();

      expect(callCount, 1);
      expect(find.text('Privacy body text'), findsOneWidget);

      await tester.fling(find.text('Privacy body text'), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(callCount, 2);
      expect(find.text('Refreshed body text'), findsOneWidget);
    },
  );
}
