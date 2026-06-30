import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Reusable "Customer Comment" + "Order Tracking" block.
///
/// The two sections are exposed individually ([CustomerCommentSection],
/// [OrderTrackingSection]) and as a combined convenience widget
/// ([OrderActivitySection]) so a screen can show either or both. All content is
/// data-driven via [CustomerComment] / [OrderTrackingStep], so the same widgets
/// serve every order state.
///
/// Example:
/// ```dart
/// OrderActivitySection(
///   comment: CustomerComment(
///     name: 'Dunya Khaled',
///     date: '25/5/2023',
///     rating: 4,
///     comment: 'Honestly, the device is amazing...',
///   ),
///   steps: [
///     OrderTrackingStep(
///       title: 'Step Name',
///       description: 'Description',
///       status: StepStatus.completed,
///       icon: Icons.calendar_today_outlined,
///     ),
///     // ...
///   ],
/// )
/// ```

/// Where a tracking step sits relative to the order's progress.
enum StepStatus { completed, current, pending }

/// A single node on the order-tracking timeline.
class OrderTrackingStep {
  const OrderTrackingStep({
    required this.title,
    required this.description,
    required this.status,
    required this.icon,
    this.accentColor = AppColors.primary500Main,
  });

  final String title;
  final String description;
  final StepStatus status;

  /// Icon shown inside the step's box (a placeholder glyph, not redesigned).
  final IconData icon;

  /// Box/icon colour for reached steps; pending steps are always muted.
  final Color accentColor;
}

/// A customer's review of an order.
class CustomerComment {
  const CustomerComment({
    required this.name,
    required this.date,
    required this.rating,
    required this.comment,
    this.avatarAsset,
  });

  final String name;
  final String date;
  final double rating;
  final String comment;

  /// Optional avatar image asset; a placeholder is shown when null.
  final String? avatarAsset;
}

/// Combined block: the customer comment above the order-tracking timeline.
/// Either part is omitted when its data is absent.
class OrderActivitySection extends StatelessWidget {
  const OrderActivitySection({super.key, this.comment, this.steps = const []});

  final CustomerComment? comment;
  final List<OrderTrackingStep> steps;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (comment != null) CustomerCommentSection(comment: comment!),
        if (comment != null && steps.isNotEmpty) const Gap(24),
        if (steps.isNotEmpty) OrderTrackingSection(steps: steps),
      ],
    );
  }
}

/// Section: a single customer review — header, star rating and the comment.
class CustomerCommentSection extends StatelessWidget {
  const CustomerCommentSection({
    super.key,
    required this.comment,
    this.title,
    this.maxLines = 3,
  });

  final CustomerComment comment;

  /// When null, falls back to the localized "Customer Comment" title.
  final String? title;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          title ?? context.translate.orderCustomerComment,
          fontSize: 20,
          weight: FontWeight.w600,
          color: AppColors.neutral1200,
        ),
        const Gap(16),
        Row(
          children: [
            _CommentAvatar(asset: comment.avatarAsset),
            const Gap(10),
            Expanded(
              child: CommonText(
                comment.name,
                fontSize: 15,
                weight: FontWeight.w700,
                color: AppColors.neutral1200,
                maxlines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Gap(8),
            CommonText(
              comment.date,
              fontSize: 13,
              weight: FontWeight.w400,
              color: AppColors.neutral400,
            ),
          ],
        ),
        const Gap(10),
        StarRating(rating: comment.rating),
        const Gap(12),
        CommonText(
          comment.comment,
          fontSize: 15,
          weight: FontWeight.w500,
          color: AppColors.neutral1200,
          maxlines: maxLines,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}

/// A row of filled/empty stars representing a rating out of [maxStars].
class StarRating extends StatelessWidget {
  const StarRating({
    super.key,
    required this.rating,
    this.maxStars = 5,
    this.size = 18,
    this.filledColor = AppColors.warning,
    this.emptyColor = AppColors.neutral300,
  });

  final double rating;
  final int maxStars;
  final double size;
  final Color filledColor;
  final Color emptyColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (int i = 0; i < maxStars; i++)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 2),
            child: Icon(
              Icons.star,
              size: size,
              color: i < rating ? filledColor : emptyColor,
            ),
          ),
      ],
    );
  }
}

/// Section: the vertical order-tracking timeline.
class OrderTrackingSection extends StatelessWidget {
  const OrderTrackingSection({
    super.key,
    required this.steps,
    this.title,
  });

  final List<OrderTrackingStep> steps;

  /// When null, falls back to the localized "Order Tracking" title.
  final String? title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CommonText(
          title ?? context.translate.orderTracking,
          fontSize: 20,
          weight: FontWeight.w600,
          color: AppColors.neutral1200,
        ),
        const Gap(16),
        for (int i = 0; i < steps.length; i++)
          _StepTile(
            step: steps[i],
            isLast: i == steps.length - 1,
            // A connector is green once the step it descends from is complete.
            topColor: i == 0
                ? Colors.transparent
                : _lineColor(steps[i - 1].status),
            bottomColor: i == steps.length - 1
                ? Colors.transparent
                : _lineColor(steps[i].status),
          ),
      ],
    );
  }

  static Color _lineColor(StepStatus status) => status == StepStatus.completed
      ? AppColors.primary500Main
      : AppColors.neutral300;
}

/// One timeline row: the status rail beside the step's icon box and text.
class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.step,
    required this.isLast,
    required this.topColor,
    required this.bottomColor,
  });

  final OrderTrackingStep step;
  final bool isLast;
  final Color topColor;
  final Color bottomColor;

  @override
  Widget build(BuildContext context) {
    final Color accent = step.status == StepStatus.pending
        ? AppColors.neutral400
        : step.accentColor;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StepRail(
            status: step.status,
            topColor: topColor,
            bottomColor: bottomColor,
          ),
          const Gap(14),
          Expanded(
            child: Padding(
              padding: EdgeInsetsDirectional.only(bottom: isLast ? 0 : 28),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _StepIconBox(icon: step.icon, color: accent),
                  const Gap(12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CommonText(
                          step.title,
                          fontSize: 16,
                          weight: FontWeight.w700,
                          color: AppColors.neutral1200,
                        ),
                        const Gap(4),
                        CommonText(
                          step.description,
                          fontSize: 14,
                          weight: FontWeight.w400,
                          color: AppColors.neutral500,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The left rail: the status node centred on the icon box with connector lines
/// running to the neighbouring steps.
class _StepRail extends StatelessWidget {
  const _StepRail({
    required this.status,
    required this.topColor,
    required this.bottomColor,
  });

  final StepStatus status;
  final Color topColor;
  final Color bottomColor;

  /// Vertical centre of the adjacent icon box, used to align the node.
  static const double _iconBoxCenter = 22;

  @override
  Widget build(BuildContext context) {
    final double nodeSize = status == StepStatus.completed ? 24 : 14;
    final double topGap = _iconBoxCenter - nodeSize / 2;

    return SizedBox(
      width: 24,
      child: Column(
        children: [
          Container(width: 2, height: topGap, color: topColor),
          _StepNode(status: status),
          Expanded(child: Container(width: 2, color: bottomColor)),
        ],
      ),
    );
  }
}

/// The status marker: a checked circle, a filled dot or a muted dot.
class _StepNode extends StatelessWidget {
  const _StepNode({required this.status});

  final StepStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case StepStatus.completed:
        return Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.surfaceGreenLight,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check,
            size: 14,
            color: AppColors.primaryGreen,
          ),
        );
      case StepStatus.current:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: AppColors.primary500Main,
            shape: BoxShape.circle,
          ),
        );
      case StepStatus.pending:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: AppColors.neutral300,
            shape: BoxShape.circle,
          ),
        );
    }
  }
}

/// The rounded icon box beside each step. The icon is a placeholder glyph.
class _StepIconBox extends StatelessWidget {
  const _StepIconBox({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}

/// Circular customer avatar; renders a placeholder when no asset is supplied.
class _CommentAvatar extends StatelessWidget {
  const _CommentAvatar({this.asset});

  final String? asset;

  @override
  Widget build(BuildContext context) {
    const double size = 36;
    if (asset == null) {
      return Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.neutral200,
          shape: BoxShape.circle,
        ),
        child: const Icon(Icons.person, size: 20, color: AppColors.neutral500),
      );
    }
    return ClipOval(
      child: Image.asset(
        asset!,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}
