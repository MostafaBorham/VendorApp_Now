import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/async_content_message_state.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import '../../../auth/domain/exceptions/vendor_auth_exception.dart';
import '../components/profile_bottom_button.dart';
import '../components/profile_identity.dart';
import '../components/profile_info_card.dart';
import '../components/profile_info_row.dart';
import '../providers/vendor_profile_provider.dart';
import 'edit_profile_screen.dart';

/// Read-only view of the vendor profile, fetched live from the backend via
/// [vendorProfileDetailsProvider].
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.translate;
    final profileAsync = ref.watch(vendorProfileDetailsProvider);

    return Scaffold(
      backgroundColor: AppColors.neutral100,
      appBar: CommonAppBarWithBackButton(title: t.moreProfileTitle),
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
          data: (session) => Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProfileIdentity(
                    name: session.storeName ?? '',
                    photoUrl: session.logoUrl,
                    child: ProfileInfoCard(
                      rows: [
                        ProfileInfoRow(
                          label: t.profileUsernameLabel,
                          value: session.storeName ?? '',
                        ),
                        ProfileInfoRow(
                          label: t.profilePhoneLabel,
                          value: session.phone ?? '',
                        ),
                        ProfileInfoRow(
                          label: t.profileEmailLabel,
                          value: session.email,
                        ),
                        ProfileInfoRow(
                          label: t.profileCountryLabel,
                          value: t.profileCountrySaudiArabia,
                        ),
                        ProfileInfoRow(
                          label: t.profileCityLabel,
                          value: session.cityName ?? t.profileCityFallback,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                child: ProfileBottomButton(
                  label: t.profileEditTitle,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const EditProfileScreen(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
