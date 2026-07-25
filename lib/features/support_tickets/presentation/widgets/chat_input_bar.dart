import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:svg_flutter/svg.dart';

import 'ticket_chat_provider.dart';

/// Largest image the composer will attach — a client-side sanity limit well
/// under the backend's 30,000,000-character base64 cap (~22 MB raw), so a
/// huge photo fails fast locally instead of after a slow upload.
const int _maxAttachmentBytes = 8 * 1024 * 1024;

/// Section: the bottom message-composer.
///
/// A rounded input plus a green send button, with an optional attach button
/// shown only while composing a brand-new ticket (the backend only accepts
/// attachments at creation time, never on a reply). Once the ticket is
/// closed the whole composer is replaced with a read-only notice.
class ChatInputBar extends ConsumerWidget {
  const ChatInputBar({super.key});

  /// Gallery picks allow selecting several photos at once (up to whatever's
  /// left of [maxTicketAttachments]); a camera capture only ever yields one.
  /// Reading every picked file into memory can take a moment, so
  /// [isPickingAttachmentProvider] is toggled around the whole operation to
  /// drive the attach button's spinner.
  Future<void> _pickAttachment(BuildContext context, WidgetRef ref) async {
    final source = await _chooseImageSource(context);
    if (source == null) return;
    if (!context.mounted) return;

    final current = ref.read(pendingAttachmentsProvider);
    final remainingSlots = maxTicketAttachments - current.length;
    if (remainingSlots <= 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.translate.attachmentLimitReached)),
        );
      return;
    }

    ref.read(isPickingAttachmentProvider.notifier).state = true;
    try {
      final List<XFile> picked;
      if (source == ImageSource.gallery) {
        picked = await ImagePicker().pickMultiImage(
          imageQuality: 85,
          limit: remainingSlots,
        );
      } else {
        final single = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        picked = single == null ? const [] : [single];
      }

      if (picked.isEmpty) return;

      final wasTruncated = picked.length > remainingSlots;
      final toRead = picked.take(remainingSlots).toList();

      final readAttachments = <PendingAttachment>[];
      var anyTooLarge = false;

      for (final file in toRead) {
        final bytes = await file.readAsBytes();
        if (bytes.length > _maxAttachmentBytes) {
          anyTooLarge = true;
          continue;
        }
        readAttachments.add(
          PendingAttachment(
            bytes: bytes,
            fileName: file.name,
            mimeType: _mimeTypeFor(file.name),
          ),
        );
      }

      ref.read(pendingAttachmentsProvider.notifier).state = [
        ...current,
        ...readAttachments,
      ];

      if (!context.mounted) return;
      if (anyTooLarge) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.translate.attachmentTooLarge)),
          );
      } else if (wasTruncated) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.translate.attachmentLimitReached)),
          );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(context.translate.attachmentPickFailed)),
        );
    } finally {
      ref.read(isPickingAttachmentProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(chatInputControllerProvider);
    final chatState = ref.watch(ticketChatProvider);
    final pendingAttachments = ref.watch(pendingAttachmentsProvider);
    final isPickingAttachment = ref.watch(isPickingAttachmentProvider);

    Future<void> send() async {
      final text = controller.text;
      final attachments = ref.read(pendingAttachmentsProvider);
      if (text.trim().isEmpty && attachments.isEmpty) return;

      final result = await ref
          .read(ticketChatProvider.notifier)
          .sendFromMe(text, attachments: attachments);

      if (!context.mounted) return;

      if (!result.isSuccess) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(
                result.errorMessage?.trim().isNotEmpty == true
                    ? result.errorMessage!
                    : context.translate.supportTicketsSendFailed,
              ),
            ),
          );
        return;
      }
      controller.clear();
      ref.read(pendingAttachmentsProvider.notifier).state = const [];
    }

    if (chatState.isClosed) {
      return SafeArea(
        top: false,
        child: Container(
          margin: const EdgeInsets.fromLTRB(18, 8, 18, 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.lock_outline,
                size: 18,
                color: AppColors.neutral500,
              ),
              const Gap(8),
              Expanded(
                child: Text(
                  context.translate.ticketClosedNotice,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.neutral600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (pendingAttachments.isNotEmpty) ...[
              _PendingAttachmentsPreview(
                attachments: pendingAttachments,
                onRemoveAt: (index) {
                  final updated = [...pendingAttachments]..removeAt(index);
                  ref.read(pendingAttachmentsProvider.notifier).state = updated;
                },
              ),
              const Gap(8),
            ],
            Row(
              children: [
                if (chatState.canAttach) ...[
                  _AttachButton(
                    isLoading: isPickingAttachment,
                    onTap: () => _pickAttachment(context, ref),
                  ),
                  const Gap(10),
                ],
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppColors.neutral200),
                    ),
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => send(),
                      onTapOutside: (_) => FocusScope.of(context).unfocus(),
                      cursorColor: AppColors.primaryGreen,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.neutral1000,
                      ),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                        hintText: context.translate.helpWriteMessageHint,
                        hintStyle: const TextStyle(
                          fontSize: 14,
                          color: AppColors.neutral400,
                        ),
                      ),
                    ),
                  ),
                ),
                const Gap(10),
                _SendButton(onTap: () => send()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Paperclip button that opens the gallery/camera source picker — shows a
/// spinner instead of the paperclip while a pick is being read into memory.
class _AttachButton extends StatelessWidget {
  const _AttachButton({required this.onTap, this.isLoading = false});

  final VoidCallback onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.neutral200),
        ),
        child: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.neutral600,
                  ),
                ),
              )
            : const Icon(
                Icons.attach_file,
                size: 20,
                color: AppColors.neutral600,
              ),
      ),
    );
  }
}

/// Horizontally scrollable strip of thumbnails for every image picked but not
/// yet sent, each with its own remove button.
class _PendingAttachmentsPreview extends StatelessWidget {
  const _PendingAttachmentsPreview({
    required this.attachments,
    required this.onRemoveAt,
  });

  final List<PendingAttachment> attachments;
  final ValueChanged<int> onRemoveAt;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: attachments.length,
        separatorBuilder: (_, _) => const Gap(8),
        itemBuilder: (_, index) => _PendingAttachmentThumbnail(
          attachment: attachments[index],
          onRemove: () => onRemoveAt(index),
        ),
      ),
    );
  }
}

class _PendingAttachmentThumbnail extends StatelessWidget {
  const _PendingAttachmentThumbnail({
    required this.attachment,
    required this.onRemove,
  });

  final PendingAttachment attachment;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(
            attachment.bytes,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: GestureDetector(
            onTap: onRemove,
            child: Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.neutral1000,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, size: 13, color: AppColors.white),
            ),
          ),
        ),
      ],
    );
  }
}

/// Green gradient circle with a send glyph (placeholder icon).
class _SendButton extends StatelessWidget {
  const _SendButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SvgPicture.asset(AppSvgIcons.sendMessageIcon),
    );
  }
}

/// Bottom sheet letting the vendor pick where the attached photo(s) come
/// from. Returns null if dismissed without a choice.
Future<ImageSource?> _chooseImageSource(BuildContext context) {
  return showModalBottomSheet<ImageSource>(
    context: context,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gap(8),
          _ImageSourceTile(
            icon: Icons.photo_library_outlined,
            label: context.translate.attachmentSourceGallery,
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
          _ImageSourceTile(
            icon: Icons.photo_camera_outlined,
            label: context.translate.attachmentSourceCamera,
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          const Gap(8),
        ],
      ),
    ),
  );
}

class _ImageSourceTile extends StatelessWidget {
  const _ImageSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.neutral600),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, color: AppColors.neutral1000),
      ),
      onTap: onTap,
    );
  }
}

String _mimeTypeFor(String fileName) {
  final extension = fileName.split('.').last.toLowerCase();
  switch (extension) {
    case 'png':
      return 'image/png';
    case 'gif':
      return 'image/gif';
    case 'webp':
      return 'image/webp';
    case 'heic':
      return 'image/heic';
    case 'jpg':
    case 'jpeg':
    default:
      return 'image/jpeg';
  }
}
