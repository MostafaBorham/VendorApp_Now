import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/core/l10n/app_localizations.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/repositories/vendor_support_tickets_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/pending_attachment.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_category.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket_thread.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_tickets_page.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/screens/create_ticket_screen.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/create_ticket_form_controller.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/presentation/controllers/support_tickets_controller.dart';

class _RecordingRepository implements VendorSupportTicketsRepositoryImpl {
  final List<
    ({
      String title,
      String description,
      String category,
      List<PendingAttachment> attachments,
      String? idempotencyKey,
    })
  >
  createCalls = [];

  Completer<SupportTicketThread>? pendingCreateCompleter;
  Object? createError;

  @override
  Future<SupportTicketThread> createTicket({
    required String title,
    required String description,
    String category = 'other',
    List<PendingAttachment> attachments = const [],
    String? idempotencyKey,
  }) async {
    createCalls.add((
      title: title,
      description: description,
      category: category,
      attachments: attachments,
      idempotencyKey: idempotencyKey,
    ));
    if (createError != null) throw createError!;
    final completer = pendingCreateCompleter;
    if (completer != null) return completer.future;
    return _thread(id: 42, number: 'TKT-42', description: description);
  }

  @override
  Future<SupportTicketsPage> listPage({
    int page = 1,
    int perPage = 20,
    String search = '',
    SupportTicketStatus? status,
  }) async => const SupportTicketsPage(tickets: [], hasMore: false);

  @override
  Future<SupportTicketThread> showTicket(int ticketId) async =>
      _thread(id: ticketId);

  @override
  Future<SupportTicketThread> reply({
    required int ticketId,
    required String body,
  }) async => _thread(id: ticketId);

  @override
  Future<List<int>> downloadAttachmentBytes(String url) async => const [];

  @override
  void dispose() {}
}

SupportTicketThread _thread({
  required int id,
  String number = '',
  String description = '',
}) {
  return SupportTicketThread(
    id: id,
    number: number,
    description: description,
    status: SupportTicketStatus.pending,
    category: SupportTicketCategory.other,
    repliesCount: 0,
  );
}

/// Seeds the form with attachments the way `pickTicketAttachments` would, so
/// the tests don't have to drive a platform image picker.
class _SeededCreateTicketFormController extends CreateTicketFormController {
  _SeededCreateTicketFormController(this.initialAttachments);

  final List<PendingAttachment> initialAttachments;

  @override
  CreateTicketFormState build() {
    super.build();
    return CreateTicketFormState(
      attachments: List.unmodifiable(initialAttachments),
    );
  }
}

final Uint8List _onePixelPng = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUB'
  'AScY42YAAAAASUVORK5CYII=',
);

PendingAttachment _attachment(String name) => PendingAttachment(
  bytes: _onePixelPng,
  fileName: name,
  mimeType: 'image/jpeg',
);

PendingAttachment _pdfAttachment(String name) => PendingAttachment(
  bytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46]),
  fileName: name,
  mimeType: 'application/pdf',
);

Widget _buildTestable({
  required _RecordingRepository repository,
  List<PendingAttachment> initialAttachments = const [],
}) {
  return ProviderScope(
    overrides: [
      vendorSupportTicketsRepositoryProvider.overrideWith((ref) => repository),
      createTicketFormProvider.overrideWith(
        () => _SeededCreateTicketFormController(initialAttachments),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const CreateTicketScreen(),
    ),
  );
}

/// Fills in everything the backend requires, leaving the form submittable.
Future<void> _fillRequiredFields(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).first, 'Order stuck');
  await tester.enterText(find.byType(TextField).last, 'It never left pending');
  await tester.pump();

  final categoryField = find.text('Choose your section / category here');
  await tester.ensureVisible(categoryField);
  await tester.pumpAndSettle();
  await tester.tap(categoryField);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Financial').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the submit button stays disabled until every required field '
      'is filled in', (tester) async {
    await tester.pumpWidget(_buildTestable(repository: _RecordingRepository()));
    await tester.pumpAndSettle();

    final button = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(button.onPressed, isNull);

    await _fillRequiredFields(tester);

    final enabled = tester.widget<ElevatedButton>(find.byType(ElevatedButton));
    expect(enabled.onPressed, isNotNull);
  });

  testWidgets('submitting hands the repository the title, description and '
      'picked category', (tester) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(_buildTestable(repository: repository));
    await tester.pumpAndSettle();
    await _fillRequiredFields(tester);

    await tester.tap(find.text('Create new ticket'));
    await tester.pumpAndSettle();

    final call = repository.createCalls.single;
    expect(call.title, 'Order stuck');
    expect(call.description, 'It never left pending');
    expect(call.category, 'financial');
  });

  testWidgets('renders a thumbnail for every picked attachment and hands them '
      'all to the repository, in order', (tester) async {
    final repository = _RecordingRepository();

    await tester.pumpWidget(
      _buildTestable(
        repository: repository,
        initialAttachments: [_attachment('a.jpg'), _attachment('b.jpg')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(2));

    await _fillRequiredFields(tester);
    await tester.tap(find.text('Create new ticket'));
    await tester.pumpAndSettle();

    final sent = repository.createCalls.single.attachments;
    expect(sent.map((a) => a.fileName), ['a.jpg', 'b.jpg']);
  });

  testWidgets('removing one picked attachment leaves the others in place', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(
        repository: _RecordingRepository(),
        initialAttachments: [
          _attachment('a.jpg'),
          _attachment('b.jpg'),
          _attachment('c.jpg'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(3));

    await tester.tap(find.byIcon(Icons.close).first);
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsNWidgets(2));
  });

  testWidgets('a PDF attachment shows a document icon, not an image preview', (
    tester,
  ) async {
    await tester.pumpWidget(
      _buildTestable(
        repository: _RecordingRepository(),
        initialAttachments: [_pdfAttachment('invoice.pdf')],
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.picture_as_pdf_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets(
    'a second submit while one is still in flight is a no-op, preventing a '
    'duplicate ticket',
    (tester) async {
      final repository = _RecordingRepository()
        ..pendingCreateCompleter = Completer<SupportTicketThread>();

      await tester.pumpWidget(_buildTestable(repository: repository));
      await tester.pumpAndSettle();
      await _fillRequiredFields(tester);

      await tester.tap(find.text('Create new ticket'));
      await tester.pump(); // in flight, unresolved

      await tester.tap(find.byType(ElevatedButton));
      await tester.pump();

      expect(repository.createCalls, hasLength(1));

      repository.pendingCreateCompleter!.complete(
        _thread(id: 42, number: 'TKT-42'),
      );
      await tester.pumpAndSettle();
    },
  );

  testWidgets(
    'retrying after a failed submit reuses the same idempotency key, so a '
    'create the backend already accepted cannot land twice',
    (tester) async {
      final repository = _RecordingRepository()
        ..createError = Exception('network down');

      await tester.pumpWidget(_buildTestable(repository: repository));
      await tester.pumpAndSettle();
      await _fillRequiredFields(tester);

      await tester.tap(find.text('Create new ticket'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create new ticket'));
      await tester.pumpAndSettle();

      expect(repository.createCalls, hasLength(2));
      expect(
        repository.createCalls[0].idempotencyKey,
        repository.createCalls[1].idempotencyKey,
      );
      expect(repository.createCalls.first.idempotencyKey, isNotEmpty);
    },
  );

  testWidgets('a successful submit pops with the created ticket so the caller '
      'can open its conversation', (tester) async {
    final repository = _RecordingRepository();
    SupportTicket? popped;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          vendorSupportTicketsRepositoryProvider.overrideWith(
            (ref) => repository,
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const Scaffold(body: SizedBox.shrink()),
        ),
      ),
    );

    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator
          .push<SupportTicket>(
            MaterialPageRoute(builder: (_) => const CreateTicketScreen()),
          )
          .then((value) => popped = value),
    );
    await tester.pumpAndSettle();

    await _fillRequiredFields(tester);
    await tester.tap(find.text('Create new ticket'));
    await tester.pumpAndSettle();

    expect(popped?.number, 'TKT-42');
  });
}
