class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.number,
    required this.preview,
    this.unreadCount = 0,
  });

  final int id;
  final String number;
  final String preview;
  final int unreadCount;

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final ticketNumber = json['ticket_number'];
    final description = json['description'];
    final title = json['title'];

    final previewSource =
        (description is String && description.trim().isNotEmpty)
        ? description
        : (title is String ? title : '');

    return SupportTicket(
      id: id is int ? id : int.tryParse('$id') ?? 0,
      number: ticketNumber is String ? ticketNumber : '$ticketNumber',
      preview: _stripHtml(previewSource),
    );
  }
}

String _stripHtml(String value) {
  final stripped = value.replaceAll(RegExp(r'<[^>]*>'), ' ');
  return stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
}
