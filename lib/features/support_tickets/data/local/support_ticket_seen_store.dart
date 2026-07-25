import 'package:shared_preferences/shared_preferences.dart';

/// Tracks, per ticket, how many replies the vendor had already seen the last
/// time they opened it.
///
/// The backend has no read/unread concept of its own — a ticket's
/// `unreadCount` is derived purely on-device by comparing this stored count
/// against the ticket's live `replies_count`.
class SupportTicketSeenStore {
  const SupportTicketSeenStore();

  static const _keyPrefix = 'support_ticket_seen_replies_';

  Future<Map<int, int>> lastSeenRepliesCounts(Iterable<int> ticketIds) async {
    final prefs = await SharedPreferences.getInstance();
    return {for (final id in ticketIds) id: prefs.getInt('$_keyPrefix$id') ?? 0};
  }

  Future<void> markSeen(int ticketId, int repliesCount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_keyPrefix$ticketId', repliesCount);
  }
}
