import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';

import '../../di/support_tickets_providers.dart';
import '../../domain/entities/pending_attachment.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_ticket_category.dart';
import '../../domain/usecases/support_tickets_queries.dart';

class CreateTicketFormState {
  const CreateTicketFormState({
    this.title = '',
    this.description = '',
    this.category,
    this.attachments = const [],
    this.isPickingAttachment = false,
    this.isSubmitting = false,
  });

  final String title;
  final String description;

  /// Null until the vendor picks one — the design opens on a placeholder
  /// rather than defaulting to "other".
  final SupportTicketCategory? category;

  final List<PendingAttachment> attachments;
  final bool isPickingAttachment;
  final bool isSubmitting;

  /// The submit button stays disabled (design: grey) until the backend's
  /// required fields are all filled in.
  bool get canSubmit =>
      !isSubmitting &&
      title.trim().isNotEmpty &&
      description.trim().isNotEmpty &&
      category != null;

  CreateTicketFormState copyWith({
    String? title,
    String? description,
    SupportTicketCategory? category,
    List<PendingAttachment>? attachments,
    bool? isPickingAttachment,
    bool? isSubmitting,
  }) {
    return CreateTicketFormState(
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      attachments: attachments ?? this.attachments,
      isPickingAttachment: isPickingAttachment ?? this.isPickingAttachment,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class CreateTicketFormController extends Notifier<CreateTicketFormState> {
  late final TextEditingController titleController = TextEditingController();
  late final TextEditingController descriptionController =
      TextEditingController();

  /// Generated once and reused across retries so a submit that failed *after*
  /// the backend accepted it cannot create the ticket twice.
  String? _idempotencyKey;

  @override
  CreateTicketFormState build() {
    ref.onDispose(titleController.dispose);
    ref.onDispose(descriptionController.dispose);
    return const CreateTicketFormState();
  }

  void setTitle(String value) => state = state.copyWith(title: value);

  void setDescription(String value) =>
      state = state.copyWith(description: value);

  void selectCategory(SupportTicketCategory category) =>
      state = state.copyWith(category: category);

  void setIsPickingAttachment(bool value) {
    if (state.isPickingAttachment == value) return;
    state = state.copyWith(isPickingAttachment: value);
  }

  void addAttachments(Iterable<PendingAttachment> attachments) {
    if (attachments.isEmpty) return;
    state = state.copyWith(
      attachments: List.unmodifiable([...state.attachments, ...attachments]),
    );
  }

  void removeAttachmentAt(int index) {
    final updated = [...state.attachments]..removeAt(index);
    state = state.copyWith(attachments: List.unmodifiable(updated));
  }

  /// Creates the ticket. Returns the newly created ticket on success, or null
  /// with the message to surface to the vendor on failure.
  Future<({SupportTicket? ticket, String? errorMessage})> submit() async {
    final current = state;
    if (!current.canSubmit) {
      return (ticket: null, errorMessage: null);
    }

    state = current.copyWith(isSubmitting: true);
    try {
      final result = await ref
          .read(createSupportTicketUseCaseProvider)
          .call(
            CreateSupportTicketCommand(
              title: current.title.trim(),
              description: current.description.trim(),
              category: current.category!,
              attachments: current.attachments,
              idempotencyKey: _idempotencyKey ??= _generateIdempotencyKey(),
            ),
          );

      final outcome = result.when(
        success: (thread) => (
          ticket: SupportTicket(
            id: thread.id,
            number: thread.number,
            preview: thread.description,
            status: thread.status,
            category: thread.category,
            repliesCount: thread.repliesCount,
          ),
          errorMessage: null,
        ),
        failure: (failure) => (ticket: null, errorMessage: failure.message),
      );
      return outcome;
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'CreateTicketFormController.submit',
      );
      rethrow;
    } finally {
      if (ref.mounted) {
        state = state.copyWith(isSubmitting: false);
      }
    }
  }

  static String _generateIdempotencyKey() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}

final createTicketFormProvider =
    NotifierProvider.autoDispose<
      CreateTicketFormController,
      CreateTicketFormState
    >(CreateTicketFormController.new);
