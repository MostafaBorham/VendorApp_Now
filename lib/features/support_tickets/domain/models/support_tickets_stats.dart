import '../utils/support_ticket_text.dart';
import 'support_ticket.dart';

/// Per-status ticket counts, as returned by the backend's `index` endpoint
/// alongside the page of tickets itself.
///
/// Important: the backend computes these counts over the *same filtered*
/// query as the list request (`ListVendorSupportTicketsQuery`/
/// `VendorSupportTicketStatsQuery` both apply the current `status`/`search`
/// filters) — so if a specific status is already selected, every count
/// except that one comes back as 0. Only a fetch with no status filter
/// yields a snapshot that's meaningful for every status at once; callers
/// should keep the last such snapshot around rather than trusting whatever
/// the most recent (possibly filtered) response says.
class SupportTicketsStats {
  const SupportTicketsStats({
    required this.total,
    required this.pending,
    required this.processing,
    required this.underReview,
    required this.closed,
  });

  final int total;
  final int pending;
  final int processing;
  final int underReview;
  final int closed;

  int forStatus(SupportTicketStatus status) => switch (status) {
    SupportTicketStatus.pending => pending,
    SupportTicketStatus.processing => processing,
    SupportTicketStatus.underReview => underReview,
    SupportTicketStatus.closed => closed,
  };

  factory SupportTicketsStats.fromJson(Map<String, dynamic> json) {
    return SupportTicketsStats(
      total: asInt(json['total']),
      pending: asInt(json['pending']),
      processing: asInt(json['processing']),
      underReview: asInt(json['under_review']),
      closed: asInt(json['closed']),
    );
  }
}
