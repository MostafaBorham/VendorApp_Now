import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/failures/app_failure.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../../../auth/domain/models/vendor_session.dart';
import '../../../support_tickets/domain/utils/attachment_signature_sniffer.dart';
import '../components/profile_bottom_button.dart';
import '../components/profile_edit_form.dart';
import '../components/profile_identity.dart';
import '../components/profile_load_error_state.dart';
import '../providers/vendor_profile_provider.dart';

const int _maxAvatarBytes = 8 * 1024 * 1024;

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _controllersSeeded = false;
  String _initialUsername = '';
  String _initialPhone = '';

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _seedControllersOnce(VendorSession session) {
    if (_controllersSeeded) return;
    _controllersSeeded = true;
    _initialUsername = session.storeName ?? '';
    _initialPhone = session.phone ?? '';
    _usernameController.text = _initialUsername;
    _phoneController.text = _initialPhone;
  }

  bool get _hasUnsavedChanges =>
      _usernameController.text.trim() != _initialUsername.trim() ||
      _phoneController.text.trim() != _initialPhone.trim();

  Future<bool> _confirmDiscardChanges() async {
    if (!_hasUnsavedChanges) return true;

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

  Future<void> _pickPhoto() async {
    final source = await _choosePhotoSource(context);
    if (source == null || !mounted) return;

    final picked = await ImagePicker().pickImage(
      source: source,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;

    final bytes = await picked.readAsBytes();
    if (!mounted) return;

    if (bytes.length > _maxAvatarBytes) {
      _showMessage(context, context.translate.attachmentTooLarge);
      return;
    }

    final sniffedMimeType = sniffImageMimeType(bytes);
    if (sniffedMimeType == null ||
        !supportedAttachmentMimeTypes.contains(sniffedMimeType)) {
      _showMessage(context, context.translate.attachmentUnsupportedFormat);
      return;
    }

    await ref
        .read(vendorProfileLogoUploadProvider.notifier)
        .upload(picked.path);
    if (!mounted) return;

    final result = ref.read(vendorProfileLogoUploadProvider);
    if (result.hasError) {
      _showMessage(context, _photoErrorMessage(context, result.error));
    }
  }

  Future<void> _handlePopInvoked(bool didPop, bool canLeaveFreely) async {
    if (didPop) return;
    if (!canLeaveFreely) {
      return;
    }

    final shouldPop = await _confirmDiscardChanges();
    if (!shouldPop || !mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final name = _usernameController.text.trim();
    final phone = _phoneController.text.trim();

    await ref
        .read(vendorProfileSaveProvider.notifier)
        .save(name: name, phone: phone.isEmpty ? null : phone);
    if (!mounted) return;

    final result = ref.read(vendorProfileSaveProvider);
    if (result.hasError) {
      _showMessage(context, _saveErrorMessage(context, result.error));
      return;
    }

    _showMessage(context, context.translate.profileSaveSuccess);
    Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.translate;
    final profileAsync = ref.watch(vendorProfileDetailsProvider);
    final isSaving = ref.watch(
      vendorProfileSaveProvider.select((s) => s.isLoading),
    );
    final isUploadingPhoto = ref.watch(
      vendorProfileLogoUploadProvider.select((s) => s.isLoading),
    );

    final canLeaveFreely = !isSaving && !isUploadingPhoto;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) =>
          _handlePopInvoked(didPop, canLeaveFreely),
      child: Scaffold(
        backgroundColor: AppColors.neutral100,
        appBar: CommonAppBarWithBackButton(title: t.profileEditTitle),
        body: SafeArea(
          child: profileAsync.when(
            loading: () => const AsyncContentLoading(),
            error: (error, _) => ProfileLoadErrorState(
              error: error,
              onRetry: () => ref.invalidate(vendorProfileDetailsProvider),
            ),
            data: (session) {
              _seedControllersOnce(session);

              return Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ProfileIdentity(
                        name: session.storeName ?? '',
                        showCameraButton: true,
                        onPickPhoto: _pickPhoto,
                        photoUrl: session.logoUrl,
                        isUploadingPhoto: isUploadingPhoto,
                        child: ProfileEditForm(
                          usernameController: _usernameController,
                          phoneController: _phoneController,
                          email: session.email,
                          cityLabel: session.cityName ?? t.profileCityFallback,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                    child: ProfileBottomButton(
                      label: t.profileSaveButton,
                      isLoading: isSaving,
                      onPressed: _save,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

String _saveErrorMessage(BuildContext context, Object? error) {
  if (error is! AppFailure) {
    return context.translate.profileSaveFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.profileSaveFailedNetwork;
  }

  return error.hasMessage
      ? error.message!
      : context.translate.profileSaveFailed;
}

String _photoErrorMessage(BuildContext context, Object? error) {
  if (error is! AppFailure) {
    return context.translate.profilePhotoUpdateFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.profilePhotoUpdateFailedNetwork;
  }

  return error.hasMessage
      ? error.message!
      : context.translate.profilePhotoUpdateFailed;
}

Future<ImageSource?> _choosePhotoSource(BuildContext context) {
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
          _PhotoSourceTile(
            icon: Icons.photo_library_outlined,
            label: context.translate.profilePhotoSourceGallery,
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.gallery),
          ),
          _PhotoSourceTile(
            icon: Icons.photo_camera_outlined,
            label: context.translate.profilePhotoSourceCamera,
            onTap: () => Navigator.of(sheetContext).pop(ImageSource.camera),
          ),
          const Gap(8),
        ],
      ),
    ),
  );
}

class _PhotoSourceTile extends StatelessWidget {
  const _PhotoSourceTile({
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
      title: Text(label, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }
}
