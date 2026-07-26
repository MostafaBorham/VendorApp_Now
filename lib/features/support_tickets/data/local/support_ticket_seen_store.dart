import 'package:shared_preferences/shared_preferences.dart';

class SupportTicketSeenStore {
  const SupportTicketSeenStore();

  static const _keyPrefix = 'support_ticket_seen_replies_';

  Future<Map<int, int>> lastSeenRepliesCounts(Iterable<int> ticketIds) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final id in ticketIds) id: prefs.getInt('$_keyPrefix$id') ?? 0,
    };
  }

  Future<void> markSeen(int ticketId, int repliesCount) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('$_keyPrefix$ticketId', repliesCount);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    final staleKeys = prefs
        .getKeys()
        .where((key) => key.startsWith(_keyPrefix))
        .toList(growable: false);
    for (final key in staleKeys) {
      await prefs.remove(key);
    }
  }
}
