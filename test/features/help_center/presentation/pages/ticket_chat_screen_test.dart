import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/help_center/presentation/pages/ticket_chat_screen.dart';
import 'package:nowdelivery_vendor_app/features/help_center/presentation/widgets/support_ticket_model.dart';
import 'package:nowdelivery_vendor_app/features/help_center/presentation/widgets/ticket_chat_provider.dart';

Widget _buildTestable(SupportTicket? ticket) {
  return MaterialApp(
    locale: const Locale('en'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: TicketChatScreen(ticket: ticket),
  );
}

void main() {
  group('seedConversationFor', () {
    test('a known ticket opens with its own preview as the first message', () {
      const ticket = SupportTicket(number: '1201', preview: 'Issue about order A');

      final seed = seedConversationFor(ticket);

      expect(seed, isNotEmpty);
      expect(seed.first.text, 'Issue about order A');
      expect(seed.first.sender, ChatSender.me);
    });

    test(
      'a brand-new ticket (null) starts completely empty — regression: '
      'every ticket used to show the identical hardcoded seed conversation '
      'regardless of which one was opened',
      () {
        expect(seedConversationFor(null), isEmpty);
      },
    );

    test('two different tickets never share the same opening message', () {
      const ticketA = SupportTicket(number: '1201', preview: 'Issue A');
      const ticketB = SupportTicket(number: '1202', preview: 'Issue B');

      expect(
        seedConversationFor(ticketA).first.text,
        isNot(seedConversationFor(ticketB).first.text),
      );
    });
  });

  testWidgets(
    'a known ticket renders its own preview as the first message',
    (tester) async {
      const ticket = SupportTicket(number: '1201', preview: 'Issue about order A');

      await tester.pumpWidget(_buildTestable(ticket));

      expect(find.text('Issue about order A'), findsOneWidget);
    },
  );

  testWidgets(
    'a brand-new ticket (no ticket passed) starts with an empty '
    "conversation rather than reusing an existing ticket's history",
    (tester) async {
      await tester.pumpWidget(_buildTestable(null));

      expect(find.text('New Ticket'), findsOneWidget);
      // No seed message of any kind — the composer is the only content.
      expect(find.byType(TextField), findsOneWidget);
    },
  );

  testWidgets(
    'sending a message in one ticket does not leak into a different ticket '
    'opened afterwards',
    (tester) async {
      const ticketA = SupportTicket(number: '1201', preview: 'Issue A');
      const ticketB = SupportTicket(number: '1202', preview: 'Issue B');

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));

      navigator.push(
        MaterialPageRoute(builder: (_) => const TicketChatScreen(ticket: ticketA)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'A note only for ticket A');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      expect(find.text('A note only for ticket A'), findsOneWidget);

      // Pop back and open a *different* ticket — a genuinely fresh screen,
      // the way tapping a different row in SupportTicketsScreen does.
      navigator.pop();
      await tester.pumpAndSettle();

      navigator.push(
        MaterialPageRoute(builder: (_) => const TicketChatScreen(ticket: ticketB)),
      );
      await tester.pumpAndSettle();

      expect(find.text('A note only for ticket A'), findsNothing);
      expect(find.text('Issue B'), findsOneWidget);
    },
  );
}
