import 'dart:typed_data';

class PendingAttachment {
  const PendingAttachment({
    this.bytes,
    this.filePath,
    required this.fileName,
    required this.mimeType,
  }) : assert(
         bytes != null || filePath != null,
         'PendingAttachment requires bytes or filePath.',
       );

  final Uint8List? bytes;
  final String? filePath;
  final String fileName;
  final String mimeType;

  bool get hasInMemoryBytes => bytes != null;
  bool get hasFilePath => filePath != null && filePath!.trim().isNotEmpty;
}
