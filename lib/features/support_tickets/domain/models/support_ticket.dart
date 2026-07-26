import 'package:nowdelivery_vendor_app/core/value_objects.dart';
import 'support_ticket_category.dart';

/// Workflow status of a support ticket, mirroring the backend's
/// `pending` / `processing` / `under_review` / `closed` states.
enum SupportTicketStatus {
  pending,
  processing,
  underReview,
  closed;

  /// Closed tickets are read-only: the backend rejects vendor replies to
  /// them, so the composer must be disabled client-side too.
  bool get isClosed => this == SupportTicketStatus.closed;

  /// The backend's own spelling for this status — used as the `status`
  /// query parameter when filtering the ticket list.
  String get rawValue => switch (this) {
    SupportTicketStatus.pending => 'pending',
    SupportTicketStatus.processing => 'processing',
    SupportTicketStatus.underReview => 'under_review',
    SupportTicketStatus.closed => 'closed',
  };

  factory SupportTicketStatus.fromRaw(Object? raw) {
    switch (raw) {
      case 'processing':
        return SupportTicketStatus.processing;
      case 'under_review':
        return SupportTicketStatus.underReview;
      case 'closed':
        return SupportTicketStatus.closed;
      case 'pending':
      default:
        return SupportTicketStatus.pending;
    }
  }
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.number,
    required this.preview,
    this.status = SupportTicketStatus.pending,
    this.category = SupportTicketCategory.other,
    this.repliesCount = 0,
    this.unreadCount = 0,
  });

  final int id;
  final String number;
  final String preview;
  final SupportTicketStatus status;
  final SupportTicketCategory category;

  /// Total replies on the ticket, as counted by the backend
  /// (`replies_count`) — used to derive [unreadCount] locally.
  final int repliesCount;

  /// Replies added since the vendor last opened this ticket. Populated by
  /// decorating the list with locally-stored "last seen" counts (the backend
  /// has no read/unread concept of its own), not by transport parsing.
  final int unreadCount;

  TicketId get ticketId => TicketId.parse(id);

  SupportTicket copyWith({int? unreadCount}) {
    return SupportTicket(
      id: id,
      number: number,
      preview: preview,
      status: status,
      category: category,
      repliesCount: repliesCount,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
