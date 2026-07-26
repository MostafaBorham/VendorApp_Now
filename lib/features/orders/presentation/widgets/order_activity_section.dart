import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

enum StepStatus { completed, current, pending }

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

  final IconData icon;

  final Color accentColor;
}

class OrderTrackingSection extends StatelessWidget {
  const OrderTrackingSection({super.key, required this.steps, this.title});

  final List<OrderTrackingStep> steps;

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
    final double nodeSize = step.status == StepStatus.completed ? 24 : 14;

    return CustomPaint(
      painter: _StepTilePainter(
        status: step.status,
        topColor: topColor,
        bottomColor: bottomColor,
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: 38,
              bottom: isLast ? 0 : 28,
            ),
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
          PositionedDirectional(
            start: 0,
            top: _StepTilePainter._nodeCenterY - nodeSize / 2,
            child: SizedBox(
              width: 24,
              child: Center(child: _StepNode(status: step.status)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepTilePainter extends CustomPainter {
  const _StepTilePainter({
    required this.status,
    required this.topColor,
    required this.bottomColor,
  });

  final StepStatus status;
  final Color topColor;
  final Color bottomColor;

  static const double _railX = 12;
  static const double _nodeCenterY = 22;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..style = PaintingStyle.fill
      ..strokeWidth = 2;

    final nodeSize = status == StepStatus.completed ? 24.0 : 14.0;
    final topEnd = _nodeCenterY - nodeSize / 2;
    final bottomStart = _nodeCenterY + nodeSize / 2;

    if (topEnd > 0) {
      linePaint.color = topColor;
      canvas.drawRect(Rect.fromLTWH(_railX - 1, 0, 2, topEnd), linePaint);
    }

    if (size.height > bottomStart) {
      linePaint.color = bottomColor;
      canvas.drawRect(
        Rect.fromLTWH(_railX - 1, bottomStart, 2, size.height - bottomStart),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StepTilePainter oldDelegate) {
    return oldDelegate.status != status ||
        oldDelegate.topColor != topColor ||
        oldDelegate.bottomColor != bottomColor;
  }
}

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
