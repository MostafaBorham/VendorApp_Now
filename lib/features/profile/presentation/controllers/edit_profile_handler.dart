import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/presentation/messaging/failure_message_resolver.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/controllers/vendor_profile_provider.dart';
import 'package:nowdelivery_vendor_app/features/profile/presentation/widgets/profile_photo_source_sheet.dart';
import 'package:nowdelivery_vendor_app/features/support_tickets/domain/utils/attachment_signature_sniffer.dart';

const int maxProfileAvatarBytes = 8 * 1024 * 1024;

class EditProfileHandler {
  EditProfileHandler({
    required this.saveNotifier,
    required this.logoUploadNotifier,
    required this.readSaveState,
    required this.readLogoUploadState,
    required this.onMessage,
    ImagePicker? imagePicker,
  }) : _imagePicker = imagePicker ?? ImagePicker();

  final VendorProfileSaveNotifier saveNotifier;
  final VendorProfileLogoUploadNotifier logoUploadNotifier;
  final AsyncValue<void> Function() readSaveState;
  final AsyncValue<void> Function() readLogoUploadState;
  final ValueChanged<String> onMessage;
  final ImagePicker _imagePicker;

  Future<bool> confirmDiscardChanges(
    BuildContext context, {
    required bool hasUnsavedChanges,
  }) async {
    if (!hasUnsavedChanges) {
      return true;
    }

    final t = context.translate;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(t.profileDiscardChangesTitle),
        content: Text(t.profileDiscardChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.commonCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              t.profileDiscardButton,
              style: const TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );

    return discard ?? false;
  }

  Future<void> pickPhoto(BuildContext context) async {
    try {
      final source = await showProfilePhotoSourceSheet(context);
      if (source == null || !context.mounted) {
        return;
      }

      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (picked == null || !context.mounted) {
        return;
      }

      final bytes = await picked.readAsBytes();
      if (!context.mounted) {
        return;
      }

      if (bytes.length > maxProfileAvatarBytes) {
        onMessage(context.translate.attachmentTooLarge);
        return;
      }

      final sniffedMimeType = sniffImageMimeType(bytes);
      if (sniffedMimeType == null ||
          !supportedAttachmentMimeTypes.contains(sniffedMimeType)) {
        onMessage(context.translate.attachmentUnsupportedFormat);
        return;
      }

      await logoUploadNotifier.upload(picked.path);
      if (!context.mounted) {
        return;
      }

      final result = readLogoUploadState();
      if (result.hasError) {
        onMessage(_photoErrorMessage(context, result.error));
      }
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      onMessage(_photoErrorMessage(context, error));
    }
  }

  Future<bool> save(
    BuildContext context, {
    required String nameEn,
    required String nameAr,
    required String phone,
  }) async {
    await saveNotifier.save(
      nameEn: nameEn,
      nameAr: nameAr,
      phone: phone.isEmpty ? null : phone,
    );
    if (!context.mounted) {
      return false;
    }

    final result = readSaveState();
    if (result.hasError) {
      onMessage(_saveErrorMessage(context, result.error));
      return false;
    }

    return true;
  }
}

String _saveErrorMessage(BuildContext context, Object? error) {
  return resolveFailureMessage(
    error,
    FailureMessageSet(
      genericMessage: context.translate.profileSaveFailed,
      networkMessage: context.translate.profileSaveFailedNetwork,
      // Only reached when the failure carries no backend message — i.e. the
      // locally rejected phone number, the one thing this form can validate.
      validationMessage: context.translate.suggestionsInvalidSaudiMobile,
    ),
  );
}

String _photoErrorMessage(BuildContext context, Object? error) {
  return resolveFailureMessage(
    error,
    FailureMessageSet(
      genericMessage: context.translate.profilePhotoUpdateFailed,
      networkMessage: context.translate.profilePhotoUpdateFailedNetwork,
    ),
  );
}
