import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import 'ticket_chat_provider.dart';

class PendingAttachmentsPreview extends StatelessWidget {
  const PendingAttachmentsPreview({
    super.key,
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

  bool get _isImage => attachment.mimeType.startsWith('image/');

  @override
  Widget build(BuildContext context) {
    final tooltip = context.translate.supportTicketsRemoveAttachmentTooltip;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _isImage
              ? Builder(
                  builder: (context) {
                    final cacheDimension =
                        (56 * MediaQuery.of(context).devicePixelRatio).round();
                    final filePath = attachment.filePath;
                    if (filePath != null && filePath.trim().isNotEmpty) {
                      return Image.file(
                        File(filePath),
                        width: 56,
                        height: 56,
                        cacheWidth: cacheDimension,
                        cacheHeight: cacheDimension,
                        fit: BoxFit.cover,
                      );
                    }

                    return Image.memory(
                      attachment.bytes!,
                      width: 56,
                      height: 56,
                      cacheWidth: cacheDimension,
                      cacheHeight: cacheDimension,
                      fit: BoxFit.cover,
                    );
                  },
                )
              : Container(
                  width: 56,
                  height: 56,
                  color: AppColors.surface,
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.picture_as_pdf_outlined,
                    size: 24,
                    color: AppColors.neutral600,
                  ),
                ),
        ),
        Positioned(
          top: -6,
          right: -6,
          child: Tooltip(
            message: tooltip,
            child: Semantics(
              button: true,
              label: tooltip,
              child: Material(
                color: Colors.transparent,
                child: InkResponse(
                  onTap: onRemove,
                  radius: 16,
                  child: Container(
                    width: 20,
                    height: 20,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: AppColors.neutral1000,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      size: 13,
                      color: AppColors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
