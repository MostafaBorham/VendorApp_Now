import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Seed conversation shown when opening ticket #1202 (matches the mockup).
const List<ChatMessage> _seedConversation = [
  ChatMessage(
    sender: ChatSender.me,
    text:
        'I Am The Owner Of "Partner Restaurant" And I Have A Problem With An '
        'Order That I Am Currently Preparing.',
  ),
  ChatMessage(
    sender: ChatSender.support,
    text:
        'Please Provide Us With The Order Number And What Issue You Are Facing '
        'In Preparing It.',
  ),
  ChatMessage(
    sender: ChatSender.me,
    text:
        'There Has Been A Sudden Shortage Of Essential Ingredients For The Meal '
        'Due To High Order Volume, And I Cannot Complete Its Preparation As '
        'Required.',
  ),
  ChatMessage(
    sender: ChatSender.support,
    text:
        'Alright, Please Contact The Customer Through The System To Offer An '
        'Alternative, Or We Can Cancel The Order And Return It To The Waiting '
        "Status To Avoid Disputes According To The Platform's Policy.",
  ),
];

/// Holds the live conversation for the open ticket. Sending a message appends
/// a new vendor bubble. autoDispose so each visit starts from the seed.
class TicketChatNotifier extends Notifier<List<ChatMessage>> {
  @override
  List<ChatMessage> build() => _seedConversation;

  void sendFromMe(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    state = [...state, ChatMessage(text: trimmed, sender: ChatSender.me)];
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
