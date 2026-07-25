import 'dart:typed_data';

/// An image the vendor picked but hasn't sent yet, held by the composer.
///
/// Lives in the domain layer (not presentation) so the repository can accept
/// it directly and own the wire-format encoding — see
/// `data/repositories/attachment_payload_encoder.dart`.
class PendingAttachment {
  const PendingAttachment({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}
