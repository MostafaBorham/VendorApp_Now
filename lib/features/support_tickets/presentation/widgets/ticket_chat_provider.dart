import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_attachment.dart';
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
  const ChatMessage({
    required this.text,
    required this.sender,
    this.attachments = const [],
  });

  final String text;
  final ChatSender sender;

  /// Only ever populated on the opening (description) message — the backend
  /// only accepts attachments when a ticket is first created, never on a
  /// reply, so no other bubble can carry one.
  final List<SupportTicketAttachment> attachments;
}

/// An image the vendor picked but hasn't sent yet, held by the composer.
class PendingAttachment {
  const PendingAttachment({
    required this.bytes,
    required this.fileName,
    required this.mimeType,
  });

  final Uint8List bytes;
  final String fileName;
  final String mimeType;
}

/// The backend accepts at most 5 attachments per ticket
/// (`StoreVendorSupportTicketRequest`'s `attachments` rule), so the composer
/// caps selection at the same number.
const int maxTicketAttachments = 5;

class TicketChatSendResult {
  const TicketChatSendResult._({required this.isSuccess, this.errorMessage});

  final bool isSuccess;
  final String? errorMessage;

  factory TicketChatSendResult.success() =>
      const TicketChatSendResult._(isSuccess: true);
  factory TicketChatSendResult.failure(String? message) =>
      TicketChatSendResult._(isSuccess: false, errorMessage: message);
}

/// The full state of one ticket conversation: its messages plus enough
/// workflow state for the composer to know whether it may still be used.
class TicketChatState {
  const TicketChatState({
    required this.messages,
    this.status = SupportTicketStatus.pending,
    this.hasTicket = false,
  });

  final List<ChatMessage> messages;
  final SupportTicketStatus status;

  /// False until the very first message has created the ticket — the
  /// backend only accepts attachments at that moment, and there is no
  /// status to show yet.
  final bool hasTicket;

  /// The backend rejects vendor replies once a ticket is closed; the
  /// composer must mirror that instead of only finding out after a failed
  /// send.
  bool get isClosed => hasTicket && status.isClosed;

  /// Attachments may only be sent on the message that creates the ticket.
  bool get canAttach => !hasTicket;

  TicketChatState copyWith({
    List<ChatMessage>? messages,
    SupportTicketStatus? status,
    bool? hasTicket,
  }) {
    return TicketChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      hasTicket: hasTicket ?? this.hasTicket,
    );
  }
}

/// Holds the live conversation for whichever ticket is currently open.
/// [TicketChatScreen] scopes a fresh instance per visit (via a nested
/// [ProviderScope] override), so switching between tickets never mixes their
/// messages up and each visit starts fresh from that ticket's own seed.
class TicketChatNotifier extends Notifier<TicketChatState> {
  TicketChatNotifier([this._ticket]);

  final SupportTicket? _ticket;
  int? _ticketId;

  @override
  TicketChatState build() {
    final ticket = _ticket;
    if (ticket == null) {
      return const TicketChatState(messages: []);
    }

    _ticketId = ticket.id;
    _refreshFromBackend(ticket.id);

    return TicketChatState(
      messages: [ChatMessage(text: ticket.preview, sender: ChatSender.me)],
      status: ticket.status,
      hasTicket: true,
    );
  }

  Future<TicketChatSendResult> sendFromMe(
    String text, {
    List<PendingAttachment> attachments = const [],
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
        final title = trimmed.length > 48 ? trimmed.substring(0, 48) : trimmed;
        ticketJson = await repository.createTicket(
          title: title,
          description: trimmed,
          attachments: [
            for (final attachment in attachments)
              {
                'file_data':
                    'data:${attachment.mimeType};base64,'
                    '${base64Encode(attachment.bytes)}',
                'file_name': attachment.fileName,
              },
          ],
        );
        _ticketId = _asInt(ticketJson['id']);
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
    NotifierProvider.autoDispose<TicketChatNotifier, TicketChatState>(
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

/// The images the vendor has picked for the ticket they're about to open —
/// cleared once sent. Scoped per-screen just like the controller above.
final pendingAttachmentsProvider =
    StateProvider.autoDispose<List<PendingAttachment>>((ref) => const []);

/// True while a gallery/camera pick is being read into memory — lets the
/// attach button show a spinner instead of its usual icon so the vendor
/// knows something is happening, since reading several full-size photos off
/// disk can take a moment.
final isPickingAttachmentProvider = StateProvider.autoDispose<bool>(
  (ref) => false,
);

TicketChatState _mapConversation(Map<String, dynamic> ticketJson) {
  final description = ticketJson['description'];
  final descriptionText = description is String ? _stripHtml(description) : '';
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
          text: body is String ? _stripHtml(body) : '',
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
    hasTicket: true,
  );
}

int _asInt(Object? value) {
  if (value is int) return value;
  return int.tryParse('$value') ?? 0;
}

String _stripHtml(String value) {
  final stripped = value.replaceAll(RegExp(r'<[^>]*>'), ' ');
  return stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
}
