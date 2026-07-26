import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket_category.dart';

class TicketChatComposerState {
  const TicketChatComposerState({
    this.pendingAttachments = const [],
    this.isPickingAttachment = false,
    this.isSending = false,
    this.selectedCategory = SupportTicketCategory.other,
  });

  final List<PendingAttachment> pendingAttachments;
  final bool isPickingAttachment;
  final bool isSending;
  final SupportTicketCategory selectedCategory;

  TicketChatComposerState copyWith({
    List<PendingAttachment>? pendingAttachments,
    bool? isPickingAttachment,
    bool? isSending,
    SupportTicketCategory? selectedCategory,
  }) {
    return TicketChatComposerState(
      pendingAttachments: pendingAttachments ?? this.pendingAttachments,
      isPickingAttachment: isPickingAttachment ?? this.isPickingAttachment,
      isSending: isSending ?? this.isSending,
      selectedCategory: selectedCategory ?? this.selectedCategory,
    );
  }
}
