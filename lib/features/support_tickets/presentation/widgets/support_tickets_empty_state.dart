import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/assets/app_icons.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';
import 'package:svg_flutter/svg.dart';

/// Shown when the vendor has no support tickets yet, once loading has
/// finished — a pull-to-refresh wraps it so the empty state can still be
/// re-checked without leaving the screen.
class SupportTicketsEmptyState extends StatelessWidget {
  const SupportTicketsEmptyState({
    super.key,
    required this.hasActiveFilter,
    required this.onRefresh,
  });

  /// True when a search term or status filter is currently applied — the
  /// vendor may well have tickets, just none matching, so the message
  /// shouldn't claim they've never opened one.
  final bool hasActiveFilter;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary500Main,
      onRefresh: onRefresh,
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SvgPicture.asset(AppSvgIcons.notFoundIcon),
                    const Gap(16),
                    CommonText(
                      hasActiveFilter
                          ? context.translate.supportTicketsNoResults
                          : context.translate.supportTicketsEmpty,
                      fontSize: 16,
                      weight: FontWeight.w500,
                      color: AppColors.neutral500,
                      alignment: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
