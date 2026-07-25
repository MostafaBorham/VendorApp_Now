import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../../domain/models/support_ticket_attachment.dart';
import '../providers/attachment_bytes_provider.dart';
import '../providers/support_tickets_provider.dart';

/// Renders one attachment inside a chat bubble: an inline thumbnail for
/// images (fetched through the authenticated download endpoint, since it
/// requires a bearer token no plain image loader could supply), or a plain
/// file chip for anything else — tapping either form downloads the bytes and
/// hands them to the OS's own viewer/share sheet via [OpenFilex], since the
/// download endpoint can't be opened directly by an external app.
class AttachmentPreview extends ConsumerWidget {
  const AttachmentPreview({super.key, required this.attachment, this.isMe = true});

  final SupportTicketAttachment attachment;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!attachment.isImage) {
      return _OpenableAttachment(
        attachment: attachment,
        isMe: isMe,
        child: (isOpening) =>
            _AttachmentFileChip(attachment: attachment, isMe: isMe, isBusy: isOpening),
      );
    }

    final bytesAsync = ref.watch(attachmentBytesProvider(attachment.downloadUrl));

    return bytesAsync.when(
      data: (bytes) => _OpenableAttachment(
        attachment: attachment,
        isMe: isMe,
        child: (isOpening) => Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.memory(
                bytes,
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    _AttachmentFileChip(attachment: attachment, isMe: isMe),
              ),
            ),
            if (isOpening)
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      loading: () => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 160,
          height: 160,
          child: Center(
            child: SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  isMe ? AppColors.white : AppColors.primary500Main,
                ),
              ),
            ),
          ),
        ),
      ),
      error: (_, _) => _OpenableAttachment(
        attachment: attachment,
        isMe: isMe,
        child: (isOpening) =>
            _AttachmentFileChip(attachment: attachment, isMe: isMe, isBusy: isOpening),
      ),
    );
  }
}

/// Downloads [attachment]'s bytes on tap, writes them to a temp file, and
/// asks the OS to open it — the only way to view a non-image (or a broken
/// image thumbnail), since the download endpoint requires an auth header no
/// external viewer could supply directly.
class _OpenableAttachment extends ConsumerStatefulWidget {
  const _OpenableAttachment({
    required this.attachment,
    required this.isMe,
    required this.child,
  });

  final SupportTicketAttachment attachment;
  final bool isMe;
  final Widget Function(bool isOpening) child;

  @override
  ConsumerState<_OpenableAttachment> createState() => _OpenableAttachmentState();
}

class _OpenableAttachmentState extends ConsumerState<_OpenableAttachment> {
  bool _isOpening = false;

  Future<void> _open() async {
    if (_isOpening) return;
    setState(() => _isOpening = true);

    try {
      final bytes = await ref
          .read(vendorSupportTicketsRepositoryProvider)
          .downloadAttachmentBytes(widget.attachment.downloadUrl);
      final path = await _writeToTempFile(widget.attachment, bytes);
      final result = await OpenFilex.open(path);

      if (!mounted) return;
      if (result.type != ResultType.done) {
        _showFailure();
      }
    } catch (_) {
      if (!mounted) return;
      _showFailure();
    } finally {
      if (mounted) setState(() => _isOpening = false);
    }
  }

  void _showFailure() {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(context.translate.attachmentOpenFailed)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(onTap: _open, child: widget.child(_isOpening));
  }
}

Future<String> _writeToTempFile(
  SupportTicketAttachment attachment,
  List<int> bytes,
) async {
  final directory = await getTemporaryDirectory();
  final safeName = attachment.originalName.replaceAll(RegExp(r'[\\/\x00]'), '_');
  final file = File('${directory.path}/attachment_${attachment.id}_$safeName');
  await file.writeAsBytes(bytes, flush: true);
  return file.path;
}

class _AttachmentFileChip extends StatelessWidget {
  const _AttachmentFileChip({
    required this.attachment,
    required this.isMe,
    this.isBusy = false,
  });

  final SupportTicketAttachment attachment;
  final bool isMe;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isMe ? AppColors.white : AppColors.neutral1000;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isMe ? Colors.white.withValues(alpha: 0.16) : AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: isMe ? null : Border.all(color: AppColors.neutral200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isBusy)
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(foreground),
              ),
            )
          else
            Icon(Icons.insert_drive_file_outlined, size: 16, color: foreground),
          const Gap(6),
          Flexible(
            child: CommonText(
              attachment.originalName,
              fontSize: 12,
              weight: FontWeight.w500,
              color: foreground,
              maxlines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
