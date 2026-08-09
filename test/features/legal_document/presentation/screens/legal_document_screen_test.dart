import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/application_information.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/legal_document_kind.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/presentation/screens/legal_document_screen.dart';
import 'package:nowdelivery_vendor_app/features/application_information/presentation/controllers/application_information_provider.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

/// Records every URL it's asked to open instead of actually launching
/// anything — swapped in via [UrlLauncherPlatform.instance] for the
/// tappable-link tests.
class _FakeUrlLauncherPlatform extends UrlLauncherPlatform {
  final List<String> launchedUrls = [];

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) async {
    launchedUrls.add(url);
    return true;
  }

  @override
  Future<bool> canLaunch(String url) async => true;

  @override
  LinkDelegate? get linkDelegate => null;
}

const _content = ApplicationInformation(
  privacy: LocalizedText(ar: 'محتوى الخصوصية', en: 'Privacy body text'),
  terms: LocalizedText(ar: 'محتوى الشروط', en: 'Terms body text'),
);

const _emptyContent = ApplicationInformation(
  privacy: LocalizedText(ar: '', en: ''),
  terms: LocalizedText(ar: 'محتوى الشروط', en: 'Terms body text'),
);

/// Paragraph bodies now render via `RichText` (so a run-in heading can be
/// bolded and a link/email made tappable — see `_LegalParagraph`), not a
/// plain `Text`/`CommonText` widget, so `find.text` never matches them.
/// This checks the `RichText`'s combined plain text instead.
Finder _richTextShowing(String substring) {
  return find.byWidgetPredicate(
    (widget) =>
        widget is RichText && widget.text.toPlainText().contains(substring),
  );
}

Widget _buildTestable({
  required LegalDocumentKind kind,
  required Future<ApplicationInformation> Function() fetch,
  Locale locale = const Locale('en'),
}) {
  return ProviderScope(
    overrides: [applicationInformationProvider.overrideWith((ref) => fetch())],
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

      expect(_richTextShowing('Privacy body text'), findsOneWidget);
      expect(_richTextShowing('Terms body text'), findsNothing);
    },
  );

  testWidgets('renders the Arabic copy when the app locale is Arabic', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(
        kind: LegalDocumentKind.terms,
        fetch: () async => _content,
        locale: const Locale('ar'),
      ),
    );
    await tester.pump();

    expect(_richTextShowing('محتوى الشروط'), findsOneWidget);
  });

  testWidgets('a transport failure (offline/timeout) shows the network-specific '
      'message, not a generic one', (tester) async {
    await tester.pumpWidget(
      _buildTestable(
        kind: LegalDocumentKind.privacy,
        fetch: () async => throw const ApplicationInformationException.transportFailure(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Couldn't Load Document"), findsOneWidget);
    expect(
      find.text(
        'Unable to load this document. Please check your connection and try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets(
    'a 5xx response shows the server-specific message, not the network one',
    (tester) async {
      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async => throw const ApplicationInformationException(500),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Something went wrong on our end. Please try again shortly.'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Unable to load this document. Please check your connection and try again.',
        ),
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

    expect(_richTextShowing('Privacy body text'), findsOneWidget);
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
                : const ApplicationInformation(
                    privacy: LocalizedText(ar: '', en: 'Refreshed body text'),
                    terms: LocalizedText(ar: '', en: ''),
                  );
          },
        ),
      );
      await tester.pump();

      expect(callCount, 1);
      expect(_richTextShowing('Privacy body text'), findsOneWidget);

      await tester.fling(
        find.byType(SingleChildScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(callCount, 2);
      expect(_richTextShowing('Refreshed body text'), findsOneWidget);
    },
  );

  group('last-updated date', () {
    testWidgets(
      'shows "Last updated" once the section has actually been published',
      (tester) async {
        final content = ApplicationInformation(
          privacy: LocalizedText(
            ar: '',
            en: 'Privacy body text',
            version: 3,
            updatedAt: DateTime(2026, 3, 15),
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final expectedDate = DateFormat.yMMMMd(
          'en',
        ).format(DateTime(2026, 3, 15));
        expect(find.textContaining(expectedDate), findsOneWidget);
      },
    );

    testWidgets(
      'shows nothing when the section has never been published (version 0)',
      (tester) async {
        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => _content,
          ),
        );
        await tester.pump();

        expect(find.textContaining('Last updated'), findsNothing);
      },
    );
  });

  group('run-in headings and links within a paragraph', () {
    testWidgets(
      'bolds a leading "Label:" run-in heading, leaving the rest of the '
      'paragraph at normal weight',
      (tester) async {
        final content = ApplicationInformation(
          privacy: const LocalizedText(
            ar: '',
            en: 'Information We Collect: we collect your store details.',
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final richText = tester.widget<RichText>(
          _richTextShowing('Information We Collect'),
        );
        final rootSpan = richText.text as TextSpan;
        final headingSpan = rootSpan.children!.first as TextSpan;
        final bodySpan = rootSpan.children!.last as TextSpan;

        expect(headingSpan.text, 'Information We Collect:');
        expect(headingSpan.style?.fontWeight, FontWeight.w700);
        expect(bodySpan.text, contains('we collect your store details.'));
        expect(bodySpan.style?.fontWeight, FontWeight.w400);
      },
    );

    testWidgets(
      'a paragraph with no "Label:" prefix is not split into a heading span',
      (tester) async {
        final content = ApplicationInformation(
          privacy: const LocalizedText(
            ar: '',
            en: 'Just a plain paragraph, nothing special.',
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final richText = tester.widget<RichText>(
          _richTextShowing('Just a plain paragraph'),
        );
        final rootSpan = richText.text as TextSpan;

        expect(rootSpan.children, hasLength(1));
        expect(
          (rootSpan.children!.single as TextSpan).style?.fontWeight,
          FontWeight.w400,
        );
      },
    );

    testWidgets(
      'renders a URL as an underlined, tappable span that opens the browser',
      (tester) async {
        final fakePlatform = _FakeUrlLauncherPlatform();
        final originalPlatform = UrlLauncherPlatform.instance;
        UrlLauncherPlatform.instance = fakePlatform;
        addTearDown(() => UrlLauncherPlatform.instance = originalPlatform);

        const url = 'https://example.com/privacy';
        final content = ApplicationInformation(
          privacy: const LocalizedText(
            ar: '',
            en: 'See $url for the full policy.',
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final richText = tester.widget<RichText>(_richTextShowing(url));
        final rootSpan = richText.text as TextSpan;
        final linkSpan = rootSpan.children!.whereType<TextSpan>().firstWhere(
          (span) => span.text == url,
        );

        expect(linkSpan.style?.decoration, TextDecoration.underline);
        expect(linkSpan.recognizer, isA<TapGestureRecognizer>());

        (linkSpan.recognizer! as TapGestureRecognizer).onTap!();
        await tester.pump();

        expect(fakePlatform.launchedUrls, [url]);
      },
    );

    testWidgets('renders an email address as a tappable mailto link', (
      tester,
    ) async {
      final fakePlatform = _FakeUrlLauncherPlatform();
      final originalPlatform = UrlLauncherPlatform.instance;
      UrlLauncherPlatform.instance = fakePlatform;
      addTearDown(() => UrlLauncherPlatform.instance = originalPlatform);

      const email = 'privacy@nowdelivery.com';
      final content = ApplicationInformation(
        privacy: const LocalizedText(
          ar: '',
          en: 'Contact $email for questions.',
        ),
        terms: const LocalizedText(ar: '', en: ''),
      );

      await tester.pumpWidget(
        _buildTestable(
          kind: LegalDocumentKind.privacy,
          fetch: () async => content,
        ),
      );
      await tester.pump();

      final richText = tester.widget<RichText>(_richTextShowing(email));
      final rootSpan = richText.text as TextSpan;
      final linkSpan = rootSpan.children!.whereType<TextSpan>().firstWhere(
        (span) => span.text == email,
      );

      (linkSpan.recognizer! as TapGestureRecognizer).onTap!();
      await tester.pump();

      expect(fakePlatform.launchedUrls, ['mailto:$email']);
    });

    testWidgets(
      'strips a sentence\'s trailing punctuation off the end of a URL '
      'match instead of opening a corrupted link',
      (tester) async {
        final fakePlatform = _FakeUrlLauncherPlatform();
        final originalPlatform = UrlLauncherPlatform.instance;
        UrlLauncherPlatform.instance = fakePlatform;
        addTearDown(() => UrlLauncherPlatform.instance = originalPlatform);

        const url = 'https://example.com/privacy';
        final content = ApplicationInformation(
          privacy: const LocalizedText(
            ar: '',
            en: 'For details see $url. Thank you.',
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final richText = tester.widget<RichText>(_richTextShowing(url));
        final rootSpan = richText.text as TextSpan;
        final linkSpan = rootSpan.children!.whereType<TextSpan>().firstWhere(
          (span) => span.recognizer != null,
        );

        // The period ending the sentence must not be part of the tappable
        // span's text or the URL it actually opens — an exact match (not
        // just "contains") proves nothing trailing slipped in.
        expect(linkSpan.text, url);

        (linkSpan.recognizer! as TapGestureRecognizer).onTap!();
        await tester.pump();

        expect(fakePlatform.launchedUrls, [url]);
      },
    );

    testWidgets(
      'strips a wrapping closing parenthesis off the end of a URL match',
      (tester) async {
        final fakePlatform = _FakeUrlLauncherPlatform();
        final originalPlatform = UrlLauncherPlatform.instance;
        UrlLauncherPlatform.instance = fakePlatform;
        addTearDown(() => UrlLauncherPlatform.instance = originalPlatform);

        const url = 'https://example.com/privacy';
        final content = ApplicationInformation(
          privacy: const LocalizedText(
            ar: '',
            en: 'More detail here ($url) if needed.',
          ),
          terms: const LocalizedText(ar: '', en: ''),
        );

        await tester.pumpWidget(
          _buildTestable(
            kind: LegalDocumentKind.privacy,
            fetch: () async => content,
          ),
        );
        await tester.pump();

        final richText = tester.widget<RichText>(_richTextShowing(url));
        final rootSpan = richText.text as TextSpan;
        final linkSpan = rootSpan.children!.whereType<TextSpan>().firstWhere(
          (span) => span.recognizer != null,
        );

        expect(linkSpan.text, url);

        (linkSpan.recognizer! as TapGestureRecognizer).onTap!();
        await tester.pump();

        expect(fakePlatform.launchedUrls, [url]);
      },
    );
  });
}
