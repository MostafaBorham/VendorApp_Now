import 'dart:typed_data';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';

import '../../domain/entities/pending_attachment.dart';
import '../../domain/utils/attachment_signature_sniffer.dart';

/// The backend only accepts this many files on a new ticket.
const int maxTicketAttachments = 5;

const int _maxImageAttachmentBytes = 8 * 1024 * 1024;

const int _maxDocumentAttachmentBytes = 15 * 1024 * 1024;

enum _AttachmentSource { gallery, camera, document }

class _RawPick {
  const _RawPick._({
    required this.name,
    required this.isDocument,
    this.path,
    this.imageFile,
    this.documentBytes,
  });

  factory _RawPick.image(XFile file) => _RawPick._(
    name: file.name,
    isDocument: false,
    path: file.path,
    imageFile: file,
  );

  factory _RawPick.document(PlatformFile file) => _RawPick._(
    name: file.name,
    isDocument: true,
    path: file.path,
    documentBytes: file.bytes,
  );

  final String name;
  final bool isDocument;
  final String? path;
  final XFile? imageFile;
  final Uint8List? documentBytes;

  Future<Uint8List?> readBytes() async {
    if (isDocument) {
      final bytes = documentBytes;
      if (bytes != null) {
        return bytes;
      }

      final localPath = path;
      if (localPath == null || localPath.trim().isEmpty) {
        return null;
      }
      return Uint8List.fromList(await File(localPath).readAsBytes());
    }

    return imageFile!.readAsBytes();
  }
}

/// Asks the vendor for files and returns the ones that passed the size and
/// format checks — at most [remainingSlots] of them. Reports every rejection
/// as a toast itself; the caller only has to store what comes back.
Future<List<PendingAttachment>> pickTicketAttachments(
  BuildContext context, {
  required int remainingSlots,
}) async {
  if (remainingSlots <= 0) {
    AppToast.showError(context, context.translate.attachmentLimitReached);
    return const [];
  }

  final source = await _chooseAttachmentSource(context);
  if (source == null || !context.mounted) return const [];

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
          withData: false,
          allowMultiple: remainingSlots > 1,
        );
        picked = result == null
            ? const []
            : [for (final file in result.files) _RawPick.document(file)];
    }

    if (picked.isEmpty) return const [];

    final wasTruncated = picked.length > remainingSlots;
    final toProcess = picked.take(remainingSlots).toList();

    final readAttachments = <PendingAttachment>[];
    var anyTooLarge = false;
    var anyUnsupportedFormat = false;

    for (final item in toProcess) {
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

          if (!looksLikePdf(bytes)) {
            anyUnsupportedFormat = true;
            continue;
          }
          readAttachments.add(
            PendingAttachment(
              filePath: item.path,
              bytes: item.path == null ? bytes : null,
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

        final sniffedMimeType = sniffImageMimeType(bytes);
        if (sniffedMimeType == null ||
            !supportedAttachmentMimeTypes.contains(sniffedMimeType)) {
          anyUnsupportedFormat = true;
          continue;
        }

        readAttachments.add(
          PendingAttachment(
            filePath: item.path,
            bytes: item.path == null ? bytes : null,
            fileName: item.name,
            mimeType: sniffedMimeType,
          ),
        );
      } catch (_) {
        anyUnsupportedFormat = true;
      }
    }

    if (!context.mounted) return readAttachments;
    if (anyUnsupportedFormat) {
      AppToast.showError(context, context.translate.attachmentUnsupportedFormat);
    } else if (anyTooLarge) {
      AppToast.showError(context, context.translate.attachmentTooLarge);
    } else if (wasTruncated) {
      AppToast.showError(context, context.translate.attachmentLimitReached);
    }

    return readAttachments;
  } catch (_) {
    if (context.mounted) {
      AppToast.showError(context, context.translate.attachmentPickFailed);
    }
    return const [];
  }
}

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
