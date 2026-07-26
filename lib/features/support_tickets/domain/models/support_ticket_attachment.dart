/// A file attached to a support ticket's opening message.
///
/// The backend only accepts attachments when a ticket is first created
/// (`StoreVendorSupportTicketRequest`) — replies never carry their own
/// attachments — so every entry here belongs to the ticket's description,
/// never to an individual reply.
class SupportTicketAttachment {
  const SupportTicketAttachment({
    required this.id,
    required this.originalName,
    required this.mimeType,
    required this.downloadUrl,
    this.sizeInBytes,
  });

  final int id;
  final String originalName;
  final String? mimeType;
  final String downloadUrl;

  /// Null when the backend didn't report a size (defensive — every current
  /// response includes it).
  final int? sizeInBytes;

  bool get isImage => (mimeType ?? '').startsWith('image/');
}
