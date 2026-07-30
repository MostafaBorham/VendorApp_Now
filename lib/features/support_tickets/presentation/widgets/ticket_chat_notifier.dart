import 'dart:async';
import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/lifecycle_polling_controller.dart';
import 'package:nowdelivery_vendor_app/core/presentation/controllers/optimistic_mutation_runner.dart';
import 'package:nowdelivery_vendor_app/core/result/app_result_async.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';
import 'package:nowdelivery_vendor_app/core/value_objects.dart';

import '../../application/support_tickets_providers.dart';
import '../../domain/usecases/support_tickets_queries.dart';
import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket_attachment.dart';
import '../../domain/models/support_ticket.dart';
import '../../domain/models/support_ticket_category.dart';
import '../../domain/models/support_ticket_thread.dart';
import 'ticket_chat_state.dart';

const Duration ticketChatPollInterval = Duration(seconds: 20);

class TicketChatNotifier extends Notifier<TicketChatState> {
  TicketChatNotifier([this._ticket]) {
    _pollingController = LifecyclePollingController(
      pollInterval: ticketChatPollInterval,
      onPoll: () async {
        final ticketId = _ticketId;
        if (ticketId == null || ticketId == 0) {
          return;
        }
        await _refreshFromBackend(ticketId);
      },
    );
  }

  final SupportTicket? _ticket;
  int? _ticketId;
  late final LifecyclePollingController _pollingController;

  String? _pendingCreateIdempotencyKey;

  String _createIdempotencyKey() {
    return _pendingCreateIdempotencyKey ??= _generateIdempotencyKey();
  }

  static String _generateIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  @override
  TicketChatState build() {
    _pollingController.attach();
    ref.onDispose(() {
      _pollingController.detach();
    });

    final ticket = _ticket;
    if (ticket == null) {
      return const TicketChatState(messages: []);
    }

    _ticketId = ticket.id;
    _refreshFromBackend(ticket.id);
    _pollingController.setActive(true, pollNow: false);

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

    final optimisticMessage = ChatMessage(text: trimmed, sender: ChatSender.me);
    state = previous.copyWith(
      messages: [...previous.messages, optimisticMessage],
    );
    _pollingController.pause();

    try {
      final outcome = await runOptimisticMutation<SupportTicketThread>(
        applyOptimistic: () {},
        action: () async {
          final ticketId = _ticketId;
          if (ticketId == null || ticketId == 0) {
            final title = _truncateForTitle(trimmed);
            final result = await ref
                .read(createSupportTicketUseCaseProvider)
                .call(
                  CreateSupportTicketCommand(
                    title: title,
                    description: trimmed,
                    category: category,
                    attachments: attachments,
                    idempotencyKey: _createIdempotencyKey(),
                  ),
                );
            final ticket = await result.asFuture();
            _ticketId = ticket.id;
            _pendingCreateIdempotencyKey = null;
            return ticket;
          }

          final result = await ref
              .read(replySupportTicketUseCaseProvider)
              .call(
                ReplySupportTicketCommand(
                  ticketId: TicketId.parse(ticketId),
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
      final ticketId = _ticketId;
      if (ref.mounted && ticketId != null && ticketId != 0) {
        _pollingController.resume();
      }
    }
  }

  Future<void> refresh() async {
    final ticketId = _ticketId;
    if (ticketId == null || ticketId == 0) {
      return;
    }
    await _refreshFromBackend(ticketId, silent: false);
  }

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

final ticketChatProvider =
    NotifierProvider.autoDispose<TicketChatNotifier, TicketChatState>(
      TicketChatNotifier.new,
    );

TicketChatState _mapConversation(SupportTicketThread ticket) {
  return TicketChatState(
    messages: ticket.conversationMessages,
    status: ticket.status,
    category: ticket.category,
    hasTicket: true,
  );
}

bool _sameTicketChatState(TicketChatState a, TicketChatState b) {
  if (!identical(a, b) &&
      (a.status != b.status ||
          a.category != b.category ||
          a.hasTicket != b.hasTicket ||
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

String _truncateForTitle(String value) {
  const maxLength = 48;
  final chars = value.characters;
  return chars.length <= maxLength ? value : chars.take(maxLength).toString();
}
