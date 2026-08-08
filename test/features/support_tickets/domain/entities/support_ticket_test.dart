import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/mappers/support_ticket_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/entities/support_ticket.dart';

void main() {
  group('SupportTicketPayloadMapper.ticketFromMap', () {
    test('parses id, ticket number, status and replies count', () {
      final ticket = SupportTicketPayloadMapper.ticketFromMap({
        'id': 42,
        'ticket_number': 'TKT-42',
        'description': 'Something is broken',
        'status': 'processing',
        'replies_count': 3,
      });

      expect(ticket.id, 42);
      expect(ticket.number, 'TKT-42');
      expect(ticket.preview, 'Something is broken');
      expect(ticket.status, SupportTicketStatus.processing);
      expect(ticket.repliesCount, 3);
      expect(ticket.unreadCount, 0);
    });

    test('falls back to the title when the description is blank', () {
      final ticket = SupportTicketPayloadMapper.ticketFromMap({
        'id': 1,
        'ticket_number': '1',
        'description': '   ',
        'title': 'Billing question',
      });

      expect(ticket.preview, 'Billing question');
    });

    test('strips HTML tags and collapses whitespace in the preview', () {
      final ticket = SupportTicketPayloadMapper.ticketFromMap({
        'id': 1,
        'ticket_number': '1',
        'description': '<p>Hello   <b>world</b></p>\n\n<br/>',
      });

      expect(ticket.preview, 'Hello world');
    });

    test('defaults to pending when status is missing or unrecognized', () {
      final missing = SupportTicketPayloadMapper.ticketFromMap({
        'id': 1,
        'ticket_number': '1',
      });
      final unknown = SupportTicketPayloadMapper.ticketFromMap({
        'id': 1,
        'ticket_number': '1',
        'status': 'something_new',
      });

      expect(missing.status, SupportTicketStatus.pending);
      expect(unknown.status, SupportTicketStatus.pending);
    });

    test('recognizes every backend status value', () {
      expect(
        SupportTicketStatus.fromRaw('under_review'),
        SupportTicketStatus.underReview,
      );
      expect(SupportTicketStatus.fromRaw('closed'), SupportTicketStatus.closed);
      expect(SupportTicketStatus.fromRaw('closed').isClosed, isTrue);
      expect(SupportTicketStatus.fromRaw('pending').isClosed, isFalse);
    });

    test('rawValue round-trips through fromRaw for every status', () {
      for (final status in SupportTicketStatus.values) {
        expect(SupportTicketStatus.fromRaw(status.rawValue), status);
      }
    });
  });

  group('SupportTicket.copyWith', () {
    test('overrides only unreadCount, keeping every other field', () {
      const original = SupportTicket(
        id: 7,
        number: '7',
        preview: 'preview',
        status: SupportTicketStatus.underReview,
        repliesCount: 5,
      );

      final decorated = original.copyWith(unreadCount: 2);

      expect(decorated.unreadCount, 2);
      expect(decorated.id, original.id);
      expect(decorated.number, original.number);
      expect(decorated.preview, original.preview);
      expect(decorated.status, original.status);
      expect(decorated.repliesCount, original.repliesCount);
    });
  });
}
