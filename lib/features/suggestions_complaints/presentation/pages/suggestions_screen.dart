import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_appbar_with_back.dart';

import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/widgets/submit_proposal_button.dart';
import 'package:nowdelivery_vendor_app/features/suggestions_complaints/presentation/widgets/suggestions_form.dart';

/// Suggestions & Complaints screen: a form for the vendor to send feedback,
/// with a pinned submit action that unlocks once every field is filled.
///
/// Reuses [OrderDetailsAppBar] (the branded green header with a white circular
/// back button) for its header.
class SuggestionsScreen extends StatelessWidget {
  const SuggestionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppBarWithBackButton(
        title: context.translate.suggestionsTitle,
      ),
      backgroundColor: AppColors.white,
      body: SuggestionsForm(),
      persistentFooterButtons: [
        Padding(
          padding: EdgeInsets.fromLTRB(18, 8, 18, 12),
          child: SubmitProposalButton(),
        ),
      ],
    );
  }
}
