import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';
import 'package:nowdelivery_vendor_app/core/widgets/labeled_input_field.dart';
import 'package:nowdelivery_vendor_app/core/widgets/primary_action_button.dart';

import '../controllers/create_ticket_form_controller.dart';
import '../widgets/attachment_picker.dart';
import '../widgets/ticket_attachments_field.dart';
import '../widgets/ticket_category_field.dart';

/// The "open a new ticket" form. Pops with the created [SupportTicket] so the
/// caller can hand straight over to its conversation.
class CreateTicketScreen extends ConsumerWidget {
  const CreateTicketScreen({super.key});

  Future<void> _pickAttachments(BuildContext context, WidgetRef ref) async {
    final controller = ref.read(createTicketFormProvider.notifier);
    final picked = ref.read(createTicketFormProvider).attachments;

    controller.setIsPickingAttachment(true);
    try {
      final attachments = await pickTicketAttachments(
        context,
        remainingSlots: maxTicketAttachments - picked.length,
      );
      controller.addAttachments(attachments);
    } finally {
      controller.setIsPickingAttachment(false);
    }
  }

  Future<void> _submit(BuildContext context, WidgetRef ref) async {
    final result = await ref.read(createTicketFormProvider.notifier).submit();
    if (!context.mounted) return;

    final ticket = result.ticket;
    if (ticket == null) {
      AppToast.showError(
        context,
        result.errorMessage?.trim().isNotEmpty == true
            ? result.errorMessage!
            : context.translate.supportTicketsSendFailed,
      );
      return;
    }

    Navigator.of(context).pop(ticket);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final form = ref.watch(createTicketFormProvider);
    final controller = ref.read(createTicketFormProvider.notifier);

    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.ticketCreateNew,
      ),
      backgroundColor: AppColors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LabeledInputField(
              label: context.translate.ticketTitleLabel,
              hint: context.translate.ticketTitleHint,
              unfilledIcon: AppSvgIcons.ticketWarningFieldIcon,
              isFilled: form.title.isNotEmpty,
              controller: controller.titleController,
              onChanged: controller.setTitle,
            ),
            const Gap(12),
            TicketCategoryField(
              selected: form.category,
              onSelected: controller.selectCategory,
            ),
            const Gap(12),
            TicketAttachmentsField(
              attachments: form.attachments,
              isPicking: form.isPickingAttachment,
              onPick: () => _pickAttachments(context, ref),
              onRemoveAt: controller.removeAttachmentAt,
            ),
            const Gap(12),
            LabeledInputField(
              label: context.translate.ticketDescriptionLabel,
              hint: context.translate.ticketDescriptionHint,
              unfilledIcon: AppSvgIcons.ticketWarningFieldIcon,
              isFilled: form.description.isNotEmpty,
              controller: controller.descriptionController,
              multiline: true,
              onChanged: controller.setDescription,
            ),
          ],
        ),
      ),
      persistentFooterButtons: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: PrimaryActionButton(
            label: context.translate.ticketCreateSubmit,
            isEnabled: form.canSubmit,
            isLoading: form.isSubmitting,
            height: 50,
            borderRadius: 8,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            onPressed: () => _submit(context, ref),
          ),
        ),
      ],
    );
  }
}
