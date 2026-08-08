import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The reply composer's own state. Attachments and the category only apply to
/// the message that *creates* a ticket, and that now happens on
/// `CreateTicketScreen` — so all that is left here is the text field and
/// whether a send is in flight.
class TicketChatComposerController extends Notifier<bool> {
  late final TextEditingController inputController = TextEditingController();

  @override
  bool build() {
    ref.onDispose(inputController.dispose);
    return false;
  }

  void setIsSending(bool value) {
    if (state == value) {
      return;
    }
    state = value;
  }

  void clearComposer() {
    inputController.clear();
    state = false;
  }
}

final ticketChatComposerProvider =
    NotifierProvider.autoDispose<TicketChatComposerController, bool>(
      TicketChatComposerController.new,
    );
