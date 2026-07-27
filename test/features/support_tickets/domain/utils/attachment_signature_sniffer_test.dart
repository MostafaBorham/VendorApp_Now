import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/utils/attachment_signature_sniffer.dart';

void main() {
  group('sniffImageMimeType', () {
    test('recognizes a JPEG signature regardless of file extension', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, 0, 0, 0]);
      expect(sniffImageMimeType(bytes), 'image/jpeg');
    });

    test('recognizes a PNG signature', () {
      final bytes = Uint8List.fromList([
        0x89,
        0x50,
        0x4E,
        0x47,
        0x0D,
        0x0A,
        0x1A,
        0x0A,
        0,
        0,
      ]);
      expect(sniffImageMimeType(bytes), 'image/png');
    });

    test('recognizes a WEBP signature (RIFF....WEBP)', () {
      final bytes = Uint8List.fromList([
        0x52,
        0x49,
        0x46,
        0x46,
        0,
        0,
        0,
        0,
        0x57,
        0x45,
        0x42,
        0x50,
      ]);
      expect(sniffImageMimeType(bytes), 'image/webp');
    });

    test(
      'recognizes a GIF signature — but it is not in the supported list',
      () {
        final bytes = Uint8List.fromList([0x47, 0x49, 0x46, 0x38, 0x39, 0x61]);
        expect(sniffImageMimeType(bytes), 'image/gif');
        expect(supportedAttachmentMimeTypes, isNot(contains('image/gif')));
      },
    );

    test(
      'returns null for anything unrecognized (e.g. genuine HEIC bytes)',
      () {
        final bytes = Uint8List.fromList([
          0,
          0,
          0,
          0x18,
          0x66,
          0x74,
          0x79,
          0x70,
        ]);
        expect(sniffImageMimeType(bytes), isNull);
      },
    );

    test('returns null rather than throwing on a too-short byte array', () {
      expect(sniffImageMimeType(Uint8List.fromList([0xFF])), isNull);
      expect(sniffImageMimeType(Uint8List(0)), isNull);
    });
  });

  test('supportedAttachmentMimeTypes matches the backend default whitelist '
      '(jpeg/png/webp — no gif, no heic)', () {
    expect(supportedAttachmentMimeTypes, [
      'image/jpeg',
      'image/png',
      'image/webp',
    ]);
  });

  group('looksLikePdf', () {
    test('recognizes the %PDF signature regardless of file extension', () {
      final bytes = Uint8List.fromList([
        0x25,
        0x50,
        0x44,
        0x46,
        0x2D,
        0x31,
        0x2E,
        0x34,
      ]);
      expect(looksLikePdf(bytes), isTrue);
    });

    test('rejects bytes that merely have a .pdf extension but are not '
        'actually a PDF (e.g. a renamed JPEG)', () {
      final bytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);
      expect(looksLikePdf(bytes), isFalse);
    });

    test('returns false rather than throwing on a too-short byte array', () {
      expect(looksLikePdf(Uint8List.fromList([0x25, 0x50])), isFalse);
      expect(looksLikePdf(Uint8List(0)), isFalse);
    });
  });
}
