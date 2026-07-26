import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

import 'submission_type_toggle.dart';
import 'suggestion_field.dart';
import 'suggestion_form_provider.dart';

class SuggestionsForm extends ConsumerWidget {
  const SuggestionsForm({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final type = ref.watch(suggestionFormProvider.select((f) => f.type));
    final nameFilled = ref.watch(
      suggestionFormProvider.select((f) => f.name.isNotEmpty),
    );
    final mobileFilled = ref.watch(
      suggestionFormProvider.select((f) => f.mobile.isNotEmpty),
    );
    final emailFilled = ref.watch(
      suggestionFormProvider.select((f) => f.email.isNotEmpty),
    );
    final messageFilled = ref.watch(
      suggestionFormProvider.select((f) => f.message.isNotEmpty),
    );
    final notifier = ref.read(suggestionFormProvider.notifier);
    final controller = ref.watch(suggestionFormControllerProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            context.translate.suggestionTypeLabel,
            fontSize: 16,
            weight: FontWeight.w600,
            color: AppColors.black,
          ),
          const Gap(10),
          SubmissionTypeToggle(type: type, onChanged: notifier.setType),
          const Gap(20),
          SuggestionField(
            label: context.translate.suggestionsNameLabel,
            hint: context.translate.suggestionsNameHint,
            focusedIcon: AppSvgIcons.nameFieldFocusedIcon,
            unfocusedIcon: AppSvgIcons.nameFieldUnfocusedIcon,
            isFilled: nameFilled,
            controller: controller.nameController,
            keyboardType: TextInputType.name,
            onChanged: notifier.setName,
          ),
          const Gap(20),
          SuggestionField(
            label: context.translate.suggestionsMobileLabel,
            hint: context.translate.suggestionsMobileHint,
            focusedIcon: AppSvgIcons.phoneFieldFocusedIcon,
            unfocusedIcon: AppSvgIcons.phoneFieldUnfocusedIcon,
            isFilled: mobileFilled,
            controller: controller.mobileController,
            keyboardType: TextInputType.phone,
            onChanged: notifier.setMobile,
          ),
          const Gap(20),
          SuggestionField(
            label: context.translate.commonEmailAddressLabel,
            hint: context.translate.commonEnterEmailHint,
            focusedIcon: AppSvgIcons.emailFieldFocusedIcon,
            unfocusedIcon: AppSvgIcons.emailFieldUnfocusedIcon,
            isFilled: emailFilled,
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: notifier.setEmail,
          ),
          const Gap(20),
          SuggestionField(
            label: context.translate.suggestionsTitle,
            hint: context.translate.suggestionsMessageHint,
            focusedIcon: AppSvgIcons.suggestionsFieldFocusedIcon,
            unfocusedIcon: AppSvgIcons.suggestionsFieldUnfocusedIcon,
            isFilled: messageFilled,
            controller: controller.messageController,
            multiline: true,
            onChanged: notifier.setMessage,
          ),
          Gap(10),
        ],
      ),
    );
  }
}
