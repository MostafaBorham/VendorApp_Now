import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Section: the "time remaining to confirm" header on a new-order card.
///
/// Shows a title above a live `mm : ss` countdown rendered as two pink boxes
/// split by a colon. The countdown ticks down once a second and stops at zero.
class OrderCountdown extends StatefulWidget {
  const OrderCountdown({super.key, required this.duration});

  final Duration duration;

  @override
  State<OrderCountdown> createState() => _OrderCountdownState();
}

class _OrderCountdownState extends State<OrderCountdown> {
  late Duration _remaining = widget.duration;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);
  }

  void _tick(Timer timer) {
    if (_remaining.inSeconds <= 0) {
      timer.cancel();
      return;
    }
    setState(() => _remaining -= const Duration(seconds: 1));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final int minutes = _remaining.inMinutes;
    final int seconds = _remaining.inSeconds % 60;

    return Column(
      children: [
        CommonText(
          context.translate.orderCountdownLabel,
          fontSize: 15,
          weight: FontWeight.w500,
          color: AppColors.neutral500,
          alignment: TextAlign.center,
        ),
        const Gap(14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _TimeBox(value: _two(minutes)),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: CommonText(
                ':',
                fontSize: 26,
                weight: FontWeight.w700,
                color: AppColors.neutral1200,
              ),
            ),
            _TimeBox(value: _two(seconds)),
          ],
        ),
      ],
    );
  }
}

/// A single pink digit box holding two countdown digits.
class _TimeBox extends StatelessWidget {
  const _TimeBox({required this.value});

  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.errorLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CommonText(
        value,
        fontSize: 28,
        weight: FontWeight.w700,
        color: AppColors.error,
      ),
    );
  }
}
