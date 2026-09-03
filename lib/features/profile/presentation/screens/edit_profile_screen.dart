import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_toast.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../../../auth/domain/entities/vendor_session.dart';
import '../controllers/edit_profile_handler.dart';
import '../controllers/vendor_profile_provider.dart';
import '../widgets/profile_bottom_button.dart';
import '../widgets/profile_edit_form.dart';
import '../widgets/profile_identity.dart';
import '../widgets/profile_load_error_state.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _usernameEnController = TextEditingController();
  final _usernameArController = TextEditingController();
  final _phoneController = TextEditingController();

  bool _controllersSeeded = false;
  String _initialUsernameEn = '';
  String _initialUsernameAr = '';
  String _initialPhone = '';

  @override
  void dispose() {
    _usernameEnController.dispose();
    _usernameArController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _seedControllersOnce(VendorSession session) {
    if (_controllersSeeded) return;
    _controllersSeeded = true;
    final translations = session.storeNameTranslations;
    _initialUsernameEn = translations?['en'] ?? '';
    _initialUsernameAr = translations?['ar'] ?? '';
    _initialPhone = session.phone ?? '';
    _usernameEnController.text = _initialUsernameEn;
    _usernameArController.text = _initialUsernameAr;
    _phoneController.text = _initialPhone;
  }

  bool get _hasUnsavedChanges =>
      _usernameEnController.text.trim() != _initialUsernameEn.trim() ||
      _usernameArController.text.trim() != _initialUsernameAr.trim() ||
      _phoneController.text.trim() != _initialPhone.trim();

  // Built once: the previous `get` rebuilt the handler — and a fresh
  // ImagePicker — on every one of its call sites.
  late final EditProfileHandler _handler = EditProfileHandler(
    saveNotifier: ref.read(vendorProfileSaveProvider.notifier),
    logoUploadNotifier: ref.read(vendorProfileLogoUploadProvider.notifier),
    readSaveState: () => ref.read(vendorProfileSaveProvider),
    readLogoUploadState: () => ref.read(vendorProfileLogoUploadProvider),
    onMessage: (message) => _showMessage(context, message),
  );

  Future<void> _pickPhoto() async {
    await _handler.pickPhoto(context);
  }

  Future<void> _handlePopInvoked(bool didPop, bool canLeaveFreely) async {
    if (didPop) return;
    if (!canLeaveFreely) {
      return;
    }

    final shouldPop = await _handler.confirmDiscardChanges(
      context,
      hasUnsavedChanges: _hasUnsavedChanges,
    );
    if (!shouldPop || !mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final nameEn = _usernameEnController.text.trim();
    final nameAr = _usernameArController.text.trim();
    final phone = _phoneController.text.trim();

    final didSave = await _handler.save(
      context,
      nameEn: nameEn,
      nameAr: nameAr,
      phone: phone,
    );
    if (didSave && mounted) {
      _initialUsernameEn = nameEn;
      _initialUsernameAr = nameAr;
      _initialPhone = phone;
      AppToast.showSuccess(context, context.translate.profileSaveSuccess);
      Navigator.of(context).pop();
    }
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
                        name: context.localizedName(
                          session.storeNameTranslations,
                        ),
                        showCameraButton: true,
                        onPickPhoto: _pickPhoto,
                        photoUrl: session.logoUrl,
                        isUploadingPhoto: isUploadingPhoto,
                        child: ProfileEditForm(
                          usernameEnController: _usernameEnController,
                          usernameArController: _usernameArController,
                          phoneController: _phoneController,
                          email: session.email,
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
  AppToast.showError(context, message);
}
