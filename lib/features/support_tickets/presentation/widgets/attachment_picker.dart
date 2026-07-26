import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';

import '../../domain/utils/attachment_signature_sniffer.dart';
import 'ticket_chat_provider.dart';

/// Largest image the composer will attach — a client-side sanity limit well
/// under the backend's 30,000,000-character base64 cap (~22 MB raw), so a
/// huge photo fails fast locally instead of after a slow upload.
const int _maxImageAttachmentBytes = 8 * 1024 * 1024;

/// Documents (PDFs) are allowed a more generous limit — a multi-page scanned
/// invoice is legitimately larger than a phone photo — while staying safely
/// under the same backend cap.
const int _maxDocumentAttachmentBytes = 15 * 1024 * 1024;

/// Where an attachment came from, so the read/validation step downstream can
/// apply the right size limit and signature check.
enum _AttachmentSource { gallery, camera, document }

/// A picked file before it's been read/validated, unifying `image_picker`'s
/// `XFile` and `file_picker`'s `PlatformFile` behind one shape.
class _RawPick {
  const _RawPick._({
    required this.name,
    required this.isDocument,
    this.imageFile,
    this.documentBytes,
  });

  factory _RawPick.image(XFile file) =>
      _RawPick._(name: file.name, isDocument: false, imageFile: file);

  factory _RawPick.document(PlatformFile file) =>
      _RawPick._(name: file.name, isDocument: true, documentBytes: file.bytes);

  final String name;
  final bool isDocument;
  final XFile? imageFile;
  final Uint8List? documentBytes;

  Future<Uint8List?> readBytes() {
    return isDocument ? Future.value(documentBytes) : imageFile!.readAsBytes();
  }
}

/// Lets the vendor pick one or more images/a PDF, validates every one of
/// them, and appends the survivors to [pendingAttachmentsProvider] — the
/// single entry point [ChatInputBar]'s attach button calls, so the composer
/// widget itself doesn't need to know anything about `image_picker` vs
/// `file_picker` or how a pick gets validated.
///
/// Gallery/document picks allow selecting several files at once (up to
/// whatever's left of [maxTicketAttachments]); a camera capture only ever
/// yields one. Reading every picked file into memory can take a moment, so
/// [isPickingAttachmentProvider] is toggled around the whole operation to
/// drive the attach button's spinner.
Future<void> pickAttachment(BuildContext context, WidgetRef ref) async {
  final source = await _chooseAttachmentSource(context);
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
    final List<_RawPick> picked;
    switch (source) {
      case _AttachmentSource.gallery:
        final files = await ImagePicker().pickMultiImage(
          imageQuality: 85,
          limit: remainingSlots,
        );
        picked = [for (final file in files) _RawPick.image(file)];
      case _AttachmentSource.camera:
        final file = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 85,
        );
        picked = file == null ? const [] : [_RawPick.image(file)];
      case _AttachmentSource.document:
        final result = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['pdf'],
          withData: true,
          allowMultiple: remainingSlots > 1,
        );
        picked = result == null
            ? const []
            : [for (final file in result.files) _RawPick.document(file)];
    }

    if (picked.isEmpty) return;

    final wasTruncated = picked.length > remainingSlots;
    final toProcess = picked.take(remainingSlots).toList();

    final readAttachments = <PendingAttachment>[];
    var anyTooLarge = false;
    var anyUnsupportedFormat = false;

    for (final item in toProcess) {
      // Each item is validated independently — one unreadable file (a
      // revoked permission, a cloud-only photo not yet downloaded, a
      // momentarily locked file) must not throw away every other file in
      // the same batch that had already been read and validated fine.
      try {
        final bytes = await item.readBytes();
        if (bytes == null) {
          anyUnsupportedFormat = true;
          continue;
        }

        if (item.isDocument) {
          if (bytes.length > _maxDocumentAttachmentBytes) {
            anyTooLarge = true;
            continue;
          }
          // The OS picker's extension filter is only a UI-level suggestion —
          // confirm the bytes are actually a PDF before trusting them.
          if (!looksLikePdf(bytes)) {
            anyUnsupportedFormat = true;
            continue;
          }
          readAttachments.add(
            PendingAttachment(
              bytes: bytes,
              fileName: item.name,
              mimeType: pdfAttachmentMimeType,
            ),
          );
          continue;
        }

        if (bytes.length > _maxImageAttachmentBytes) {
          anyTooLarge = true;
          continue;
        }

        // Never trust the file name/extension for the wire format — image
        // compression frequently re-encodes the source (e.g. HEIC → JPEG)
        // without renaming it. Reject anything whose actual bytes aren't one
        // of the backend's supported types instead of mislabeling it.
        final sniffedMimeType = sniffImageMimeType(bytes);
        if (sniffedMimeType == null ||
            !supportedAttachmentMimeTypes.contains(sniffedMimeType)) {
          anyUnsupportedFormat = true;
          continue;
        }

        readAttachments.add(
          PendingAttachment(
            bytes: bytes,
            fileName: item.name,
            mimeType: sniffedMimeType,
          ),
        );
      } catch (_) {
        anyUnsupportedFormat = true;
      }
    }

    ref.read(pendingAttachmentsProvider.notifier).state = [
      ...current,
      ...readAttachments,
    ];

    if (!context.mounted) return;
    if (anyUnsupportedFormat) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.translate.attachmentUnsupportedFormat),
          ),
        );
    } else if (anyTooLarge) {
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

/// Bottom sheet letting the vendor pick where the attachment comes from.
/// Returns null if dismissed without a choice.
Future<_AttachmentSource?> _chooseAttachmentSource(BuildContext context) {
  return showModalBottomSheet<_AttachmentSource>(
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
          _AttachmentSourceTile(
            icon: Icons.photo_library_outlined,
            label: context.translate.attachmentSourceGallery,
            onTap: () =>
                Navigator.of(sheetContext).pop(_AttachmentSource.gallery),
          ),
          _AttachmentSourceTile(
            icon: Icons.photo_camera_outlined,
            label: context.translate.attachmentSourceCamera,
            onTap: () =>
                Navigator.of(sheetContext).pop(_AttachmentSource.camera),
          ),
          _AttachmentSourceTile(
            icon: Icons.picture_as_pdf_outlined,
            label: context.translate.attachmentSourceDocument,
            onTap: () =>
                Navigator.of(sheetContext).pop(_AttachmentSource.document),
          ),
          const Gap(8),
        ],
      ),
    ),
  );
}

class _AttachmentSourceTile extends StatelessWidget {
  const _AttachmentSourceTile({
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
