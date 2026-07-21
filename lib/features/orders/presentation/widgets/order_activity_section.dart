import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// The order-tracking timeline shown on the order-details screen for an
/// order that has left `pending` (accepted, preparing, ready, on the way,
/// delivered, or a dead end like rejected/cancelled) — a brand-new pending
/// order has no history yet, so it has nothing to show here.
///
/// Data-driven via [OrderTrackingStep], fed from the backend's
/// `GET /vendor/orders/{id}/timeline` (see `OrderTimelineRepository`).
///
/// Example:
/// ```dart
/// OrderTrackingSection(
///   steps: [
///     OrderTrackingStep(
///       title: 'Accepted',
///       description: '12:04 PM',
///       status: StepStatus.completed,
///       icon: Icons.check_circle_outline,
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

/// Section: the vertical order-tracking timeline.
class OrderTrackingSection extends StatelessWidget {
  const OrderTrackingSection({super.key, required this.steps, this.title});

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
