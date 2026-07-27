import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/data/mappers/vendor_complaint_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/data/mappers/support_ticket_payload_mapper.dart';

void main() {
  test('VendorComplaintPayloadMapper tolerates non-string status/type', () {
    expect(
      () => VendorComplaintPayloadMapper.fromMap({
        'id': 1,
        'reference': 'ref',
        'type': {'value': 'suggestion'},
        'message': 'hello',
        'status': 7,
        'created_at': '2024-01-01T00:00:00Z',
      }),
      returnsNormally,
    );
  });

  test('SupportTicketPayloadMapper tolerates non-string mime_type', () {
    expect(
      () => SupportTicketPayloadMapper.attachmentFromMap({
        'id': 1,
        'download_url': 'https://example.test/file',
        'original_name': 'file.png',
        'mime_type': {'type': 'image/png'},
        'size': 10,
      }),
      returnsNormally,
    );
  });
}
