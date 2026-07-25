import 'dart:async';

import 'package:characters/characters.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_attachment.dart';
import '../../domain/models/support_ticket_category.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../../domain/utils/support_ticket_text.dart';
import '../providers/support_tickets_provider.dart';
import 'ticket_chat_state.dart';

/// How often an open conversation re-checks the backend for new admin
/// replies. There's no push/WebSocket channel for this, so a lightweight
/// poll — only while this specific ticket's screen is on-screen, stopped via
/// [Ref.onDispose] the moment it isn't — is the pragmatic middle ground
/// between "never updates" and standing up real-time infrastructure.
const Duration ticketChatPollInterval = Duration(seconds: 20);

/// Holds the live conversation for whichever ticket is currently open.
/// [TicketChatScreen] scopes a fresh instance per visit (via a nested
/// [ProviderScope] override), so switching between tickets never mixes their
/// messages up and each visit starts fresh from that ticket's own seed.
class TicketChatNotifier extends Notifier<TicketChatState> {
  TicketChatNotifier([this._ticket]);

  final SupportTicket? _ticket;
  int? _ticketId;
  Timer? _pollTimer;

  @override
  TicketChatState build() {
    ref.onDispose(() => _pollTimer?.cancel());

    final ticket = _ticket;
    if (ticket == null) {
      return const TicketChatState(messages: []);
    }

    _ticketId = ticket.id;
    _refreshFromBackend(ticket.id);
    _startPolling(ticket.id);

    return TicketChatState(
      messages: [ChatMessage(text: ticket.preview, sender: ChatSender.me)],
      status: ticket.status,
      category: ticket.category,
      hasTicket: true,
    );
  }

  Future<TicketChatSendResult> sendFromMe(
    String text, {
    List<PendingAttachment> attachments = const [],
    SupportTicketCategory category = SupportTicketCategory.other,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return TicketChatSendResult.failure(null);
    }

    final previous = state;
    if (previous.isClosed) {
      return TicketChatSendResult.failure(null);
    }

    state = previous.copyWith(
      messages: [
        ...previous.messages,
        ChatMessage(text: trimmed, sender: ChatSender.me),
      ],
    );

    try {
      final repository = ref.read(vendorSupportTicketsRepositoryProvider);

      final ticketId = _ticketId;
      Map<String, dynamic> ticketJson;

      if (ticketId == null || ticketId == 0) {
        final title = _truncateForTitle(trimmed);
        ticketJson = await repository.createTicket(
          title: title,
          description: trimmed,
          category: category.rawValue,
          attachments: attachments,
        );
        _ticketId = asInt(ticketJson['id']);
        // Guarded the same way as the `state` write below: if the screen
        // was popped while createTicket() was in flight, this Notifier's
        // `ref.onDispose` already ran (and found no timer yet to cancel) —
        // starting one now would leak it forever, since nothing is left to
        // stop it.
        if (ref.mounted && _ticketId != null && _ticketId != 0) {
          _startPolling(_ticketId!);
        }
      } else {
        ticketJson = await repository.reply(ticketId: ticketId, body: trimmed);
      }

      // The vendor may have navigated away (popping this screen's
      // ProviderScope) while the request above was still in flight — it
      // still completed server-side, but there's no state left to update,
      // and writing to `state` on a disposed Notifier throws
      // UnmountedRefException. `ref.mounted` is the documented guard for
      // exactly this "did I outlive my own async call" situation.
      if (ref.mounted) {
        state = _mapConversation(ticketJson);
      }
      return TicketChatSendResult.success();
    } on VendorSupportTicketsException catch (error) {
      if (ref.mounted) {
        state = previous;
      }
      return TicketChatSendResult.failure(error.message);
    } catch (_) {
      if (ref.mounted) {
        state = previous;
      }
      return TicketChatSendResult.failure(null);
    }
  }

  /// Manually re-checks the backend — wired to a pull-to-refresh gesture so
  /// the vendor isn't limited to waiting out [ticketChatPollInterval].
  Future<void> refresh() async {
    final ticketId = _ticketId;
    if (ticketId == null || ticketId == 0) {
      return;
    }
    await _refreshFromBackend(ticketId);
  }

  void _startPolling(int ticketId) {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(
      ticketChatPollInterval,
      (_) => _refreshFromBackend(ticketId),
    );
  }

  Future<void> _refreshFromBackend(int ticketId) async {
    try {
      final ticketJson = await ref
          .read(vendorSupportTicketsRepositoryProvider)
          .showTicket(ticketId);
      if (ref.mounted) {
        state = _mapConversation(ticketJson);
      }
    } catch (_) {}
  }
}

final ticketChatProvider =
    NotifierProvider.autoDispose<TicketChatNotifier, TicketChatState>(
      TicketChatNotifier.new,
    );

TicketChatState _mapConversation(Map<String, dynamic> ticketJson) {
  final description = ticketJson['description'];
  final descriptionText = description is String
      ? sanitizeDescriptionText(description)
      : '';
  final messages = <ChatMessage>[];

  final rawAttachments = ticketJson['attachments'];
  final attachments = rawAttachments is List
      ? rawAttachments
            .whereType<Map<String, dynamic>>()
            .map(SupportTicketAttachment.fromJson)
            .toList()
      : const <SupportTicketAttachment>[];

  if (descriptionText.isNotEmpty || attachments.isNotEmpty) {
    messages.add(
      ChatMessage(
        text: descriptionText,
        sender: ChatSender.me,
        attachments: attachments,
      ),
    );
  }

  final replies = ticketJson['replies'];
  if (replies is List) {
    final typedReplies = replies
        .whereType<Map<String, dynamic>>()
        .toList()
        .reversed;
    for (final reply in typedReplies) {
      final body = reply['body'];
      final sender = reply['sender'];
      final senderType = sender is Map<String, dynamic> ? sender['type'] : null;

      messages.add(
        ChatMessage(
          // Unlike the description, the backend never sanitizes or
          // HTML-entity-encodes reply bodies (`SupportTicketService` stores
          // them as plain `trim($body)`) — running `sanitizeDescriptionText`
          // on this would corrupt any literal `<`/`>` a person typed.
          text: body is String ? body.trim() : '',
          sender: senderType == 'admin' ? ChatSender.support : ChatSender.me,
        ),
      );
    }
  }

  final visibleMessages = messages
      .where(
        (message) =>
            message.text.trim().isNotEmpty || message.attachments.isNotEmpty,
      )
      .toList();

  return TicketChatState(
    messages: visibleMessages,
    status: SupportTicketStatus.fromRaw(ticketJson['status']),
    category: SupportTicketCategory.fromRaw(ticketJson['category']),
    hasTicket: true,
  );
}

/// A 48-character title preview of the vendor's first message. Truncates by
/// grapheme cluster (via `characters`), not raw UTF-16 code units — a plain
/// `String.substring(0, 48)` can split a surrogate pair or an emoji made of
/// several combined code points right down the middle.
String _truncateForTitle(String value) {
  const maxLength = 48;
  final chars = value.characters;
  return chars.length <= maxLength ? value : chars.take(maxLength).toString();
}
