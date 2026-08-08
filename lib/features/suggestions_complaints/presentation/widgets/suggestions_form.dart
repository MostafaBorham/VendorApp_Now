import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/validation/name_validator.dart';
import 'package:nowdelivery_vendor_app/core/validation/phone_validator.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:nowdelivery_vendor_app/core/widgets/labeled_input_field.dart';

import 'submission_type_toggle.dart';
import '../controllers/suggestion_form_controller.dart';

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
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CommonText(
            context.translate.submissionTypeLabel,
            fontSize: 16,
            weight: FontWeight.w500,
            color: AppColors.neutral1200,
          ),
          const Gap(8),
          SubmissionTypeToggle(type: type, onChanged: notifier.setType),
          const Gap(12),
          LabeledInputField(
            label: context.translate.suggestionsNameLabel,
            hint: context.translate.suggestionsNameHint,
            filledIcon: AppSvgIcons.nameFieldFocusedIcon,
            unfilledIcon: AppSvgIcons.nameFieldUnfocusedIcon,
            isFilled: nameFilled,
            controller: controller.nameController,
            keyboardType: TextInputType.name,
            inputFormatters: nameInputFormatters,
            onChanged: notifier.setName,
          ),
          const Gap(12),
          LabeledInputField(
            label: context.translate.suggestionsMobileLabel,
            hint: context.translate.suggestionsMobileHint,
            filledIcon: AppSvgIcons.phoneFieldFocusedIcon,
            unfilledIcon: AppSvgIcons.phoneFieldUnfocusedIcon,
            isFilled: mobileFilled,
            controller: controller.mobileController,
            keyboardType: TextInputType.phone,
            inputFormatters: phoneInputFormatters,
            onChanged: notifier.setMobile,
          ),
          const Gap(12),
          LabeledInputField(
            label: context.translate.commonEmailAddressLabel,
            hint: context.translate.commonEnterEmailHint,
            filledIcon: AppSvgIcons.emailFieldFocusedIcon,
            unfilledIcon: AppSvgIcons.emailFieldUnfocusedIcon,
            isFilled: emailFilled,
            controller: controller.emailController,
            keyboardType: TextInputType.emailAddress,
            onChanged: notifier.setEmail,
          ),
          const Gap(12),
          LabeledInputField(
            label: context.translate.suggestionsTitle,
            hint: context.translate.suggestionsMessageHint,
            filledIcon: AppSvgIcons.suggestionsFieldFocusedIcon,
            unfilledIcon: AppSvgIcons.suggestionsFieldUnfocusedIcon,
            isFilled: messageFilled,
            controller: controller.messageController,
            multiline: true,
            onChanged: notifier.setMessage,
          ),
        ],
      ),
    );
  }
}
