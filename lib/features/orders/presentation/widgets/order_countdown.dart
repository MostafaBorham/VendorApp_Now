import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

class OrderCountdown extends StatefulWidget {
  const OrderCountdown({
    super.key,
    required this.duration,
    this.deadline,
    this.onExpired,
  });

  final Duration duration;

  final DateTime? deadline;

  final VoidCallback? onExpired;

  @override
  State<OrderCountdown> createState() => _OrderCountdownState();
}

class _OrderCountdownState extends State<OrderCountdown>
    with WidgetsBindingObserver {
  late bool _isExpired;
  late Duration _remaining;
  late Duration _overtime;
  Timer? _timer;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final deadline = widget.deadline;
    final initialDuration = deadline != null
        ? deadline.difference(clock.now())
        : widget.duration;
    _isExpired = initialDuration.isNegative;
    _remaining = _isExpired ? Duration.zero : initialDuration;
    _overtime = _isExpired ? -initialDuration : Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);

    if (_isExpired) {
      _notifyExpired();
    }
  }

  void _tick(Timer timer) {
    setState(() {
      if (_isExpired) {
        _overtime += const Duration(seconds: 1);
      } else if (_remaining.inSeconds <= 1) {
        _isExpired = true;
        _remaining = Duration.zero;
        _notifyExpired();
      } else {
        _remaining -= const Duration(seconds: 1);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (pausedAt == null) return;
        final elapsed = clock.now().difference(pausedAt);
        if (!elapsed.isNegative && elapsed > Duration.zero) {
          _catchUp(elapsed);
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _pausedAt ??= clock.now();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _catchUp(Duration elapsed) {
    setState(() {
      if (_isExpired) {
        _overtime += elapsed;
      } else if (elapsed >= _remaining) {
        final overshoot = elapsed - _remaining;
        _isExpired = true;
        _remaining = Duration.zero;
        _overtime = overshoot;
        _notifyExpired();
      } else {
        _remaining -= elapsed;
      }
    });
  }

  void _notifyExpired() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onExpired?.call();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  String _two(int value) => value.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final Duration shown = _isExpired ? _overtime : _remaining;
    final int minutes = shown.inMinutes;
    final int seconds = shown.inSeconds % 60;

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
          textDirection: TextDirection.ltr,
          children: [
            _TimeBox(value: _two(minutes), isExpired: _isExpired),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 10),
              child: CommonText(
                ':',
                fontSize: 26,
                weight: FontWeight.w700,
                color: AppColors.neutral1200,
              ),
            ),
            _TimeBox(value: _two(seconds), isExpired: _isExpired),
          ],
        ),
      ],
    );
  }
}

class _TimeBox extends StatelessWidget {
  const _TimeBox({required this.value, required this.isExpired});

  final String value;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: isExpired ? AppColors.errorLight : AppColors.surfaceGreenLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: CommonText(
        value,
        fontSize: 28,
        weight: FontWeight.w700,
        color: isExpired ? AppColors.error : AppColors.primaryGreen,
      ),
    );
  }
}
