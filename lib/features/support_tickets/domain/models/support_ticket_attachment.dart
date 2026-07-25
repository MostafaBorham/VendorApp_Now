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
  });

  final int id;
  final String originalName;
  final String? mimeType;
  final String downloadUrl;

  bool get isImage => (mimeType ?? '').startsWith('image/');

  factory SupportTicketAttachment.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final downloadUrl = json['download_url'];
    final originalName = json['original_name'];

    return SupportTicketAttachment(
      id: id is int ? id : int.tryParse('$id') ?? 0,
      originalName: originalName is String ? originalName : 'attachment',
      mimeType: json['mime_type'] as String?,
      downloadUrl: downloadUrl is String ? downloadUrl : '',
    );
  }
}
