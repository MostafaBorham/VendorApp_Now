/// A row in the Support Tickets list.
class SupportTicket {
  const SupportTicket({
    required this.number,
    required this.preview,
    this.unreadCount = 0,
  });

  /// Ticket number without the leading "#", e.g. "1202". Doubles as the
  /// ticket's identity: [TicketChatScreen] and the underlying chat state key
  /// off of it so each ticket keeps its own conversation.
  final String number;

  /// First line of the conversation, shown as a preview.
  final String preview;

  /// Number of unread replies; 0 hides the badge.
  final int unreadCount;
}

const String _samplePreview =
    'Hello, I Need Your Help To Cancel My Reservation For The Upcoming Event '
    'Due To Some Circumstances. Can You Assist Me?';

/// Placeholder tickets matching the mockup.
const List<SupportTicket> supportTicketsSample = [
  SupportTicket(number: '1202', preview: _samplePreview, unreadCount: 2),
  SupportTicket(number: '1201', preview: _samplePreview),
  SupportTicket(number: '1200', preview: _samplePreview),
  SupportTicket(number: '1999', preview: _samplePreview),
  SupportTicket(number: '1998', preview: _samplePreview),
  SupportTicket(number: '1997', preview: _samplePreview),
];
