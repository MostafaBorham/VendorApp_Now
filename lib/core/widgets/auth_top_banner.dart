import 'package:flutter/material.dart';
import 'package:nowdelivery_vendor_app/core/widgets/app_header_background.dart';

/// Green auth header: 68px of content below the status bar, the watermark on the
/// leading edge, and a 44px back button inset 18/12 from the leading top corner
/// sitting on top of it.
///
/// Same chrome as [AppHeaderBackground]-based app bars, minus the title — the
/// auth screens compose it into their body rather than a Scaffold's appBar slot,
/// and drive the back action themselves.
class AuthTopBanner extends StatelessWidget {
  const AuthTopBanner({super.key, required this.onBackPressed});

  final VoidCallback onBackPressed;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: AppHeaderBackground(logoAtStart: true)),
        SafeArea(
          bottom: false,
          child: SizedBox(
            height: 68,
            width: double.infinity,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 18, top: 12),
                child: AppHeaderBackButton(onTap: onBackPressed),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
