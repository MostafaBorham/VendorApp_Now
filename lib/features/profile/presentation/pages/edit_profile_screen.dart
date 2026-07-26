import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../../../auth/data/models/vendor_session.dart';
import '../../../auth/domain/exceptions/vendor_auth_exception.dart';
import '../../../support_tickets/domain/utils/attachment_signature_sniffer.dart';
import '../components/profile_bottom_button.dart';
import '../components/profile_edit_form.dart';
import '../components/profile_identity.dart';
import '../providers/vendor_profile_provider.dart';

/// Client-side sanity cap for a picked avatar — well under the backend's
/// `UpdateVendorImageRequest` limit (50 MB by default), matching the same
/// image cap `attachment_picker.dart` already uses for chat attachments, so
/// a huge photo is rejected instantly instead of after a slow upload.
const int _maxAvatarBytes = 8 * 1024 * 1024;

/// Edit view of the vendor profile — username/phone are saved via
/// [vendorProfileSaveProvider], the avatar via
/// [vendorProfileLogoUploadProvider].
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _usernameController = TextEditingController();
  final _phoneController = TextEditingController();

  // The fetched profile only ever seeds the controllers once — a later
  // refetch (e.g. triggered by a successful photo upload while this screen
  // is still open) must not clobber text the vendor is mid-way through
  // editing.
  bool _controllersSeeded = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _seedControllersOnce(VendorSession session) {
    if (_controllersSeeded) return;
    _controllersSeeded = true;
    _usernameController.text = session.storeName ?? '';
    _phoneController.text = session.phone ?? '';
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

    // Never trust the picked file's declared type — `image_picker`'s
    // `imageQuality` compression frequently re-encodes the source (e.g.
    // HEIC → JPEG) without renaming it, and the backend rejects anything
    // that isn't actually jpg/jpeg/png/webp regardless of what the file is
    // named. Reject client-side instead of spending an upload finding out.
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

    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: CommonAppBarWithBackButton(title: t.profileEditTitle),
      body: SafeArea(
        child: profileAsync.when(
          loading: () => const AsyncContentLoading(),
          error: (error, _) {
            final isServerFailure =
                error is VendorAuthException && error.isServerFailure;
            return AsyncContentMessageState(
              title: t.profileLoadErrorTitle,
              message: isServerFailure
                  ? t.profileServerErrorMessage
                  : t.profileLoadErrorMessage,
              onRetry: () => ref.invalidate(vendorProfileDetailsProvider),
            );
          },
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
    );
  }
}

void _showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// A network failure never carries a presentable message — always the
/// fixed, localized "no internet" copy. Anything else (validation/server/
/// unknown) prefers the backend's own crafted message when one came back
/// (e.g. "The phone has already been taken."), falling back to a generic
/// failure message otherwise. Mirrors `submit_proposal_button.dart`'s
/// `_errorMessage`.
String _saveErrorMessage(BuildContext context, Object? error) {
  if (error is! VendorAuthException) {
    return context.translate.profileSaveFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.profileSaveFailedNetwork;
  }

  return error.hasMessage
      ? error.message!
      : context.translate.profileSaveFailed;
}

/// Same classification as [_saveErrorMessage], distinct copy: a rejected
/// upload most often means a genuine backend-side validation failure the
/// client-side size/format checks in [_EditProfileScreenState._pickPhoto]
/// didn't catch (e.g. a corrupt file, or a size limit that changed
/// server-side) — the backend's own message is worth showing here too.
String _photoErrorMessage(BuildContext context, Object? error) {
  if (error is! VendorAuthException) {
    return context.translate.profilePhotoUpdateFailed;
  }

  if (error.isNetworkFailure) {
    return context.translate.profilePhotoUpdateFailedNetwork;
  }

  return error.hasMessage
      ? error.message!
      : context.translate.profilePhotoUpdateFailed;
}

/// Bottom sheet letting the vendor pick where the new avatar comes from —
/// mirrors `attachment_picker.dart`'s source sheet. Returns null if
/// dismissed without a choice.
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
