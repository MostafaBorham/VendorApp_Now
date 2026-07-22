import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../suggestions_complaints/domain/models/support_ticket.dart';
import '../../domain/exceptions/vendor_support_tickets_exception.dart';
import '../providers/support_tickets_provider.dart';

/// Who sent a chat message.
enum ChatSender {
  /// The vendor (the current user) — green bubble on the left.
  me,

  /// The support agent — bordered white bubble on the right with an avatar.
  support,
}

/// A single message in a support-ticket conversation.
class ChatMessage {
  const ChatMessage({required this.text, required this.sender});

  final String text;
  final ChatSender sender;
}

class TicketChatSendResult {
  const TicketChatSendResult._({required this.isSuccess, this.errorMessage});

  final bool isSuccess;
  final String? errorMessage;

  factory TicketChatSendResult.success() =>
      const TicketChatSendResult._(isSuccess: true);
  factory TicketChatSendResult.failure(String? message) =>
      TicketChatSendResult._(isSuccess: false, errorMessage: message);
}

/// Holds the live conversation for whichever ticket is currently open.
/// [TicketChatScreen] scopes a fresh instance per visit (via a nested
/// [ProviderScope] override seeded from [seedConversationFor]), so switching
/// between tickets never mixes their messages up and each visit starts
/// fresh from that ticket's own seed.
class TicketChatNotifier extends Notifier<List<ChatMessage>> {
  TicketChatNotifier([this._ticket]);

  final SupportTicket? _ticket;
  int? _ticketId;

  @override
  List<ChatMessage> build() {
    final ticket = _ticket;
    if (ticket == null) {
      return const [];
    }

    _ticketId = ticket.id;
    _refreshFromBackend(ticket.id);

    return [ChatMessage(text: ticket.preview, sender: ChatSender.me)];
  }

  Future<TicketChatSendResult> sendFromMe(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return TicketChatSendResult.failure(null);
    }

    final previous = state;
    state = [...state, ChatMessage(text: trimmed, sender: ChatSender.me)];

    try {
      final repository = ref.read(vendorSupportTicketsRepositoryProvider);

      final ticketId = _ticketId;
      Map<String, dynamic> ticketJson;

      if (ticketId == null || ticketId == 0) {
        final title = trimmed.length > 48 ? trimmed.substring(0, 48) : trimmed;
        ticketJson = await repository.createTicket(
          title: title,
          description: trimmed,
        );
        _ticketId = ticketJson['id'] is int
            ? ticketJson['id'] as int
            : int.tryParse('${ticketJson['id']}');
      } else {
        ticketJson = await repository.reply(ticketId: ticketId, body: trimmed);
      }

      state = _mapConversation(ticketJson);
      return TicketChatSendResult.success();
    } on VendorSupportTicketsException catch (error) {
      state = previous;
      return TicketChatSendResult.failure(error.message);
    } catch (_) {
      state = previous;
      return TicketChatSendResult.failure(null);
    }
  }

  Future<void> _refreshFromBackend(int ticketId) async {
    try {
      final ticketJson = await ref
          .read(vendorSupportTicketsRepositoryProvider)
          .showTicket(ticketId);
      state = _mapConversation(ticketJson);
    } catch (_) {}
  }
}

final ticketChatProvider =
    NotifierProvider.autoDispose<TicketChatNotifier, List<ChatMessage>>(
      TicketChatNotifier.new,
    );

/// Owns the message-input controller so the input bar stays a [ConsumerWidget]
/// (no [StatefulWidget]); disposed automatically with the screen.
final chatInputControllerProvider = Provider.autoDispose<TextEditingController>(
  (ref) {
    final controller = TextEditingController();
    ref.onDispose(controller.dispose);
    return controller;
  },
);

List<ChatMessage> _mapConversation(Map<String, dynamic> ticketJson) {
  final description = ticketJson['description'];
  final descriptionText = description is String ? _stripHtml(description) : '';
  final messages = <ChatMessage>[];

  if (descriptionText.isNotEmpty) {
    messages.add(ChatMessage(text: descriptionText, sender: ChatSender.me));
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
          text: body is String ? _stripHtml(body) : '',
          sender: senderType == 'admin' ? ChatSender.support : ChatSender.me,
        ),
      );
    }
  }

  return messages.where((message) => message.text.trim().isNotEmpty).toList();
}

String _stripHtml(String value) {
  final stripped = value.replaceAll(RegExp(r'<[^>]*>'), ' ');
  return stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
}
