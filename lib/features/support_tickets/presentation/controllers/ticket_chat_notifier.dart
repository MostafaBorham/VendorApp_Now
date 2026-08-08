import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/lifecycle_polling_controller.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/optimistic_mutation_runner.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../../application/support_tickets_providers.dart';
import '../../domain/usecases/support_tickets_queries.dart';
import '../../domain/entities/support_ticket_attachment.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_ticket_thread.dart';
import 'ticket_chat_state.dart';

const Duration ticketChatPollInterval = Duration(seconds: 20);

/// Drives one existing ticket's conversation. Creating a ticket is a separate
/// flow (`CreateTicketScreen`), so this only ever replies to a ticket that the
/// backend already knows about.
class TicketChatNotifier extends Notifier<TicketChatState> {
  TicketChatNotifier(this._ticket) {
    _pollingController = LifecyclePollingController(
      pollInterval: ticketChatPollInterval,
      onPoll: () => _refreshFromBackend(_ticket.id),
    );
  }

  final SupportTicket _ticket;
  late final LifecyclePollingController _pollingController;

  @override
  TicketChatState build() {
    _pollingController.attach();
    ref.onDispose(() {
      _pollingController.detach();
    });

    _refreshFromBackend(_ticket.id);
    _pollingController.setActive(true, pollNow: false);

    return TicketChatState(
      messages: [ChatMessage(text: _ticket.preview, sender: ChatSender.me)],
      status: _ticket.status,
      category: _ticket.category,
    );
  }

  Future<TicketChatSendResult> sendFromMe(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return TicketChatSendResult.failure(null);
    }

    final previous = state;
    if (previous.isClosed) {
      return TicketChatSendResult.failure(null);
    }

    final optimisticMessage = ChatMessage(text: trimmed, sender: ChatSender.me);
    state = previous.copyWith(
      messages: [...previous.messages, optimisticMessage],
    );
    _pollingController.pause();

    try {
      final outcome = await runOptimisticMutation<SupportTicketThread>(
        applyOptimistic: () {},
        action: () async {
          final result = await ref
              .read(replySupportTicketUseCaseProvider)
              .call(
                ReplySupportTicketCommand(
                  ticketId: TicketId.parse(_ticket.id),
                  body: trimmed,
                ),
              );
          return result.asFuture();
        },
        isActive: () => ref.mounted,
        commit: (ticket) {
          _replaceStateIfChanged(_mapConversation(ticket));
        },
        rollback: () {
          state = state.copyWith(
            messages: state.messages
                .where((message) => !identical(message, optimisticMessage))
                .toList(),
          );
        },
        onUnexpectedError: (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'TicketChatNotifier.sendFromMe',
          );
        },
      );

      if (!outcome.isSuccess) {
        return TicketChatSendResult.failure(outcome.failure?.message);
      }

      return TicketChatSendResult.success();
    } finally {
      if (ref.mounted) {
        _pollingController.resume();
      }
    }
  }

  Future<void> refresh() => _refreshFromBackend(_ticket.id, silent: false);

  Future<void> _refreshFromBackend(int ticketId, {bool silent = true}) async {
    try {
      final result = await ref
          .read(showSupportTicketUseCaseProvider)
          .call(ShowSupportTicketQuery(TicketId.parse(ticketId)));
      final ticket = await result.asFuture();
      if (ref.mounted) {
        _replaceStateIfChanged(_mapConversation(ticket));
      }
    } catch (error, stack) {
      if (silent) return;
      CrashReporter.recordError(
        error,
        stack,
        reason: 'TicketChatNotifier.refresh',
      );
      rethrow;
    }
  }

  void _replaceStateIfChanged(TicketChatState next) {
    if (_sameTicketChatState(state, next)) {
      return;
    }
    state = next;
  }
}

/// Always overridden per-screen with the ticket being viewed — see
/// `TicketChatScreen`.
final ticketChatProvider =
    NotifierProvider.autoDispose<TicketChatNotifier, TicketChatState>(
      () => throw UnimplementedError(
        'ticketChatProvider must be overridden with the ticket being viewed.',
      ),
    );

TicketChatState _mapConversation(SupportTicketThread ticket) {
  return TicketChatState(
    messages: ticket.conversationMessages,
    status: ticket.status,
    category: ticket.category,
  );
}

bool _sameTicketChatState(TicketChatState a, TicketChatState b) {
  if (!identical(a, b) &&
      (a.status != b.status ||
          a.category != b.category ||
          a.messages.length != b.messages.length)) {
    return false;
  }

  if (identical(a, b)) {
    return true;
  }

  for (var i = 0; i < a.messages.length; i++) {
    final left = a.messages[i];
    final right = b.messages[i];
    if (left.text != right.text ||
        left.sender != right.sender ||
        !_sameAttachments(left.attachments, right.attachments)) {
      return false;
    }
  }

  return true;
}

bool _sameAttachments(
  List<SupportTicketAttachment> left,
  List<SupportTicketAttachment> right,
) {
  if (left.length != right.length) {
    return false;
  }

  for (var i = 0; i < left.length; i++) {
    final leftItem = left[i];
    final rightItem = right[i];
    if (leftItem.id != rightItem.id ||
        leftItem.originalName != rightItem.originalName ||
        leftItem.mimeType != rightItem.mimeType ||
        leftItem.downloadUrl != rightItem.downloadUrl ||
        leftItem.sizeInBytes != rightItem.sizeInBytes) {
      return false;
    }
  }

  return true;
}
