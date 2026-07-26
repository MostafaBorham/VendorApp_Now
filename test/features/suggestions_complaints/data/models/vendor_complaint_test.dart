import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/data/mappers/vendor_complaint_payload_mapper.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_status.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/domain/constants/complaint_submission_type.dart';

void main() {
  group('VendorComplaintPayloadMapper.fromMap', () {
    test('parses a fully-populated complaint', () {
      final submission = VendorComplaintPayloadMapper.fromMap({
        'id': 42,
        'reference': 'CMP-00042',
        'type': 'complaint',
        'message': 'The courier was late.',
        'status': 'in_review',
        'admin_note': 'We are looking into this.',
        'created_at': '2026-03-15T10:00:00+00:00',
      });

      expect(submission.id, 42);
      expect(submission.reference, 'CMP-00042');
      expect(submission.type, ComplaintSubmissionType.complaint);
      expect(submission.message, 'The courier was late.');
      expect(submission.status, ComplaintStatus.inReview);
      expect(submission.adminNote, 'We are looking into this.');
      expect(submission.createdAt, isNotNull);
    });

    test('a resolved suggestion parses correctly', () {
      final submission = VendorComplaintPayloadMapper.fromMap({
        'id': 1,
        'reference': 'CMP-00001',
        'type': 'suggestion',
        'message': 'Add dark mode.',
        'status': 'resolved',
        'admin_note': null,
        'created_at': '2026-01-01T00:00:00+00:00',
      });

      expect(submission.type, ComplaintSubmissionType.suggestion);
      expect(submission.status, ComplaintStatus.resolved);
      expect(submission.adminNote, isNull);
    });

    test('an unset/unknown status falls back to "new", not a crash', () {
      final submission = VendorComplaintPayloadMapper.fromMap({
        'id': 2,
        'reference': 'CMP-00002',
        'type': 'suggestion',
        'message': 'Body',
        'status': null,
      });

      expect(submission.status, ComplaintStatus.newSubmission);
    });

    test('a blank admin_note is treated the same as no reply at all', () {
      final submission = VendorComplaintPayloadMapper.fromMap({
        'id': 3,
        'reference': 'CMP-00003',
        'type': 'suggestion',
        'message': 'Body',
        'admin_note': '   ',
      });

      expect(submission.adminNote, isNull);
    });

    test(
      'malformed/missing fields fall back to safe defaults instead of throwing',
      () {
        final submission = VendorComplaintPayloadMapper.fromMap(const {});

        expect(submission.id, 0);
        expect(submission.reference, '');
        expect(submission.type, ComplaintSubmissionType.suggestion);
        expect(submission.message, '');
        expect(submission.status, ComplaintStatus.newSubmission);
        expect(submission.adminNote, isNull);
        expect(submission.createdAt, isNull);
      },
    );

    test('a malformed created_at falls back to null instead of throwing', () {
      final submission = VendorComplaintPayloadMapper.fromMap({
        'id': 4,
        'reference': 'CMP-00004',
        'created_at': 'not-a-date',
      });

      expect(submission.createdAt, isNull);
    });
  });
}
