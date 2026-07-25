import 'dart:typed_data';

/// The only image mime types `StoreVendorSupportTicketRequest` accepts by
/// default (`config('attachments.allowed_mimetypes')`).
const List<String> supportedAttachmentMimeTypes = [
  'image/jpeg',
  'image/png',
  'image/webp',
];

/// Identifies an image's real format from its magic-number signature.
///
/// The picked file's *declared* type (its extension, or even `XFile.mimeType`
/// on some platforms) can't be trusted: `image_picker`'s `imageQuality`
/// compression frequently re-encodes the source into JPEG or PNG — Android's
/// `ImageResizer` always re-saves through `Bitmap.CompressFormat.PNG` or
/// `.JPEG` — without ever updating the file name, so a HEIC photo can arrive
/// named `IMG_1234.HEIC` while its actual bytes are a JPEG. Sending a
/// mismatched declared type risks the backend rejecting bytes that are
/// perfectly valid, or worse, mislabeling the file. Sniffing the bytes
/// themselves is the only way to know what was actually picked.
String? sniffImageMimeType(Uint8List bytes) {
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }

  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }

  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }

  if (bytes.length >= 4 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38) {
    return 'image/gif';
  }

  return null;
}

/// The mime type used for a document attachment — `application/pdf` is
/// allowed by the backend's attachment whitelist alongside the 3 image
/// types above.
const String pdfAttachmentMimeType = 'application/pdf';

/// Confirms a picked "document" is actually a PDF from its magic number
/// (`%PDF`), for the same reason [sniffImageMimeType] never trusts a picked
/// image's declared type: the OS file picker's extension filter is only a
/// UI-level suggestion, easily bypassed by a renamed file, and the backend
/// would otherwise store whatever bytes arrive under a mime type that says
/// "PDF" regardless of whether they are one.
bool looksLikePdf(Uint8List bytes) {
  return bytes.length >= 4 &&
      bytes[0] == 0x25 && // %
      bytes[1] == 0x50 && // P
      bytes[2] == 0x44 && // D
      bytes[3] == 0x46; // F
}
