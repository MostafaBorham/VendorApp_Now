import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket_category.dart';
import 'ticket_chat_composer_state.dart';

export '../../domain/models/pending_attachment.dart';
export 'ticket_chat_composer_state.dart';

const int maxTicketAttachments = 5;

class TicketChatComposerController extends Notifier<TicketChatComposerState> {
  late final TextEditingController inputController = TextEditingController();

  @override
  TicketChatComposerState build() {
    ref.onDispose(inputController.dispose);
    return const TicketChatComposerState();
  }

  void setPendingAttachments(List<PendingAttachment> attachments) {
    state = state.copyWith(pendingAttachments: List.unmodifiable(attachments));
  }

  void addPendingAttachments(Iterable<PendingAttachment> attachments) {
    state = state.copyWith(
      pendingAttachments: List.unmodifiable([
        ...state.pendingAttachments,
        ...attachments,
      ]),
    );
  }

  void removePendingAttachmentAt(int index) {
    final updated = [...state.pendingAttachments]..removeAt(index);
    state = state.copyWith(pendingAttachments: List.unmodifiable(updated));
  }

  void clearPendingAttachments() {
    if (state.pendingAttachments.isEmpty) {
      return;
    }
    state = state.copyWith(pendingAttachments: const []);
  }

  void setIsPickingAttachment(bool value) {
    if (state.isPickingAttachment == value) {
      return;
    }
    state = state.copyWith(isPickingAttachment: value);
  }

  void setIsSending(bool value) {
    if (state.isSending == value) {
      return;
    }
    state = state.copyWith(isSending: value);
  }

  void selectCategory(SupportTicketCategory category) {
    if (state.selectedCategory == category) {
      return;
    }
    state = state.copyWith(selectedCategory: category);
  }

  void clearComposer() {
    inputController.clear();
    state = state.copyWith(
      pendingAttachments: const [],
      isPickingAttachment: false,
      isSending: false,
      selectedCategory: SupportTicketCategory.other,
    );
  }
}

final ticketChatComposerProvider =
    NotifierProvider.autoDispose<
      TicketChatComposerController,
      TicketChatComposerState
    >(TicketChatComposerController.new);
