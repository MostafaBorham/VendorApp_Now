import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../domain/models/pending_attachment.dart';
import '../../domain/models/support_ticket_category.dart';

export '../../domain/models/pending_attachment.dart';

/// The backend accepts at most 5 attachments per ticket
/// (`StoreVendorSupportTicketRequest`'s `attachments` rule), so the composer
/// caps selection at the same number.
const int maxTicketAttachments = 5;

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

/// The category the vendor has chosen for the ticket they're about to open
/// — only meaningful before the ticket exists (see [TicketChatState.canAttach]).
final selectedTicketCategoryProvider =
    StateProvider.autoDispose<SupportTicketCategory>(
      (ref) => SupportTicketCategory.other,
    );

/// True while a send (create/reply) request is in flight — disables the send
/// button so a rapid double-tap, or a retry after what looked like a timeout
/// but actually succeeded server-side, can't fire a second request and
/// create a duplicate ticket/reply.
final isSendingProvider = StateProvider.autoDispose<bool>((ref) => false);
