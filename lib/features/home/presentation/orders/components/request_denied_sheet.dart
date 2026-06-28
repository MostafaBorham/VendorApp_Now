import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Shows the "Request Denied" bottom sheet that warns the vendor and collects a
/// denial reason.
///
/// Resolves to the entered reason when the vendor confirms with "Denial", or
/// `null` when they choose "Reversal" or dismiss the sheet.
Future<String?> showRequestDeniedSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const RequestDeniedSheet(),
  );
}

/// Bottom sheet shown before denying a purchase request: a warning, a reason
/// field and the Reversal / Denial actions.
class RequestDeniedSheet extends StatefulWidget {
  const RequestDeniedSheet({super.key});

  @override
  State<RequestDeniedSheet> createState() => _RequestDeniedSheetState();
}

class _RequestDeniedSheetState extends State<RequestDeniedSheet> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  void _onReversal() => Navigator.of(context).pop();

  void _onDenial() => Navigator.of(context).pop(_reasonController.text.trim());

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Lift the sheet above the keyboard when the reason field is focused.
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(
                child: CommonText(
                  'Request Denied',
                  fontSize: 18,
                  weight: FontWeight.w700,
                  color: AppColors.neutral1200,
                ),
              ),
              const Gap(14),
              const Divider(height: 1, thickness: 1, color: AppColors.neutral200),
              const Gap(18),
              const _WarningBanner(),
              const Gap(20),
              const CommonText(
                'Reason for denial',
                fontSize: 16,
                weight: FontWeight.w700,
                color: AppColors.neutral1200,
              ),
              const Gap(12),
              _ReasonField(controller: _reasonController),
              const Gap(20),
              Row(
                children: [
                  Expanded(child: _ReversalButton(onPressed: _onReversal)),
                  const Gap(12),
                  Expanded(child: _DenialButton(onPressed: _onDenial)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pale-red banner cautioning against unjustified denials.
class _WarningBanner extends StatelessWidget {
  const _WarningBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: RichText(
        text: const TextSpan(
          style: TextStyle(
            fontSize: 15,
            height: 1.45,
            color: AppColors.danger,
          ),
          children: [
            TextSpan(
              text: 'Warning: ',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            TextSpan(
              text:
                  'Denying Requests Without A Significant Reason Violates The '
                  'Terms Of Use, And Repeatedly Denying Purchase Requests May '
                  'Lead To Account Suspension As Well As A Decrease In Store '
                  'Rating.',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

/// Bordered multi-line field for the denial reason. The leading basket glyph is
/// a placeholder icon, not redesigned.
class _ReasonField extends StatelessWidget {
  const _ReasonField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.neutral300),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shopping_basket_outlined,
            size: 22,
            color: AppColors.neutral400,
          ),
          const Gap(10),
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 5,
              maxLines: 6,
              textInputAction: TextInputAction.newline,
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.neutral1200,
              ),
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Please Enter Your Reason For Denial Here In Detail..',
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: AppColors.neutral400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Outlined, green "Reversal" (cancel) action.
class _ReversalButton extends StatelessWidget {
  const _ReversalButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary500Main,
          side: const BorderSide(color: AppColors.primary500Main, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const CommonText(
          'Reversal',
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.primary500Main,
        ),
      ),
    );
  }
}

/// Filled, red "Denial" (confirm) action.
class _DenialButton extends StatelessWidget {
  const _DenialButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColors.danger,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const CommonText(
          'Denial',
          fontSize: 16,
          weight: FontWeight.w700,
          color: AppColors.white,
        ),
      ),
    );
  }
}
