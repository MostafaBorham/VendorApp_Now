/// Barrel file: the ticket chat feature's state/providers used to all live
/// here as one file. They're now split by responsibility (message model in
/// the domain layer, [TicketChatState]/[TicketChatSendResult], the
/// composer-scoped UI providers, and [TicketChatNotifier] itself) — this
/// re-exports all of them so the many existing call sites don't need their
/// imports touched.
library;

export '../../domain/entities/chat_message.dart';
export 'ticket_chat_state.dart';
export 'ticket_chat_composer_controller.dart';
export 'ticket_chat_notifier.dart';
