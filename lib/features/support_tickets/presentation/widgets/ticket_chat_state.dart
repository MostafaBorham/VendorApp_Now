import '../../domain/models/chat_message.dart';
import '../../domain/models/support_ticket_category.dart';
import '../../domain/models/support_ticket.dart';

export '../../domain/models/chat_message.dart';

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
    this.category = SupportTicketCategory.other,
    this.hasTicket = false,
  });

  final List<ChatMessage> messages;
  final SupportTicketStatus status;
  final SupportTicketCategory category;

  /// False until the very first message has created the ticket — the
  /// backend only accepts attachments at that moment, and there is no
  /// status to show yet.
  final bool hasTicket;

  /// The backend rejects vendor replies once a ticket is closed; the
  /// composer must mirror that instead of only finding out after a failed
  /// send.
  bool get isClosed => hasTicket && status.isClosed;

  /// Attachments (and the category picker) only apply to the message that
  /// creates the ticket.
  bool get canAttach => !hasTicket;

  TicketChatState copyWith({
    List<ChatMessage>? messages,
    SupportTicketStatus? status,
    SupportTicketCategory? category,
    bool? hasTicket,
  }) {
    return TicketChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      category: category ?? this.category,
      hasTicket: hasTicket ?? this.hasTicket,
    );
  }
}
