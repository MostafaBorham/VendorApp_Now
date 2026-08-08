import '../../domain/entities/chat_message.dart';
import '../../domain/entities/support_ticket_category.dart';
import '../../domain/entities/support_ticket.dart';

export '../../domain/entities/chat_message.dart';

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
  });

  final List<ChatMessage> messages;
  final SupportTicketStatus status;
  final SupportTicketCategory category;

  /// The backend rejects vendor replies once a ticket is closed; the
  /// composer must mirror that instead of only finding out after a failed
  /// send.
  bool get isClosed => status.isClosed;

  TicketChatState copyWith({
    List<ChatMessage>? messages,
    SupportTicketStatus? status,
    SupportTicketCategory? category,
  }) {
    return TicketChatState(
      messages: messages ?? this.messages,
      status: status ?? this.status,
      category: category ?? this.category,
    );
  }
}
