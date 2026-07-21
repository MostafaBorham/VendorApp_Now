import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:nowdelivery_vendor_app/core/extentions.dart';
import 'package:nowdelivery_vendor_app/core/theme/app_colors.dart';
import 'package:nowdelivery_vendor_app/core/widgets/common_text.dart';

/// Section: the "time remaining to confirm" header on a new-order card.
///
/// Shows a title above a live `mm : ss` countdown rendered as two boxes split
/// by a colon. While time remains it ticks down in green; the instant it
/// reaches zero the boxes turn red and start counting up instead, tracking
/// how far over the response deadline the vendor now is.
class OrderCountdown extends StatefulWidget {
  const OrderCountdown({
    super.key,
    required this.duration,
    this.deadline,
    this.onExpired,
  });

  final Duration duration;

  /// The order's real, absolute response deadline, when known — the source
  /// of truth [initState] computes the starting shown value from instead of
  /// trusting [duration] directly.
  ///
  /// [duration] is a relative snapshot taken whenever the order was last
  /// fetched/mapped; it only stays correct for as long as this exact widget
  /// instance survives ticking it down/up itself. If this widget's state is
  /// ever recreated for any reason — a parent list rebuild, a route
  /// transition, anything that doesn't preserve it — reading [duration]
  /// again would restart from that old snapshot instead of the real current
  /// position. Passing the absolute [deadline] instead means a fresh
  /// [initState] always recomputes against real elapsed time rather than
  /// silently resetting.
  final DateTime? deadline;

  /// Fired exactly once, the instant this order's response deadline is
  /// reached — including immediately, if the starting duration was already
  /// negative when this widget was built. Lets a parent silently re-check
  /// whether the backend has since auto-rejected the order, without the
  /// vendor having to pull-to-refresh to find out.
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

  /// Wall-clock time this widget last went into the background, or `null`
  /// while foregrounded. [Timer.periodic] ticks are only ever 1 second apart
  /// while the app is actually running in the foreground — backgrounded (not
  /// killed) the OS can pause or throttle them indefinitely, so resuming
  /// would otherwise leave the shown value stuck wherever it was when
  /// backgrounded instead of reflecting the real elapsed time. See
  /// [didChangeAppLifecycleState].
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // These three must be assigned eagerly, here, rather than as `late ...
    // = expr` field initializers: `_overtime`'s value depends on
    // `_isExpired`, but `_overtime` is only ever *read* for the first time
    // well after a tick has already flipped `_isExpired` to true. A lazy
    // `late` initializer runs on first read, not at construction — so it
    // would evaluate `_isExpired ? ... : ...` against that already-mutated
    // value instead of the one true at construction time, seeding
    // `_overtime` from `-widget.duration` instead of `Duration.zero`.
    //
    // A duration that was already negative when this widget was built means
    // the order was already overdue by fetch time — start straight in the
    // expired/overtime state rather than counting down through a fake
    // positive remainder first.
    final deadline = widget.deadline;
    final initialDuration = deadline != null
        ? deadline.difference(clock.now())
        : widget.duration;
    _isExpired = initialDuration.isNegative;
    _remaining = _isExpired ? Duration.zero : initialDuration;
    _overtime = _isExpired ? -initialDuration : Duration.zero;
    _timer = Timer.periodic(const Duration(seconds: 1), _tick);

    if (_isExpired) {
      // Already overdue at fetch time — notify straight away rather than
      // waiting for a tick that will never come (the timer only fires
      // on transitions, and there is none to make here).
      _notifyExpired();
    }
  }

  void _tick(Timer timer) {
    setState(() {
      if (_isExpired) {
        _overtime += const Duration(seconds: 1);
      } else if (_remaining.inSeconds <= 1) {
        // This tick is the exact instant the deadline is reached: flip to
        // expired now, in the same tick, rather than one tick later — doing
        // it a tick later would permanently lose 1 second of overtime, since
        // that tick's elapsed second would never be counted.
        _isExpired = true;
        _remaining = Duration.zero;
        _notifyExpired();
      } else {
        _remaining -= const Duration(seconds: 1);
      }
    });
  }

  /// Records when the app leaves the foreground and, once it returns, adds
  /// however much real wall-clock time actually passed — catching up
  /// whatever the (possibly zero) ticks that fired while backgrounded
  /// didn't account for, so the shown value is correct however long the app
  /// was away, rather than just picking up from wherever it happened to be.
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
    // Defer past the current build/setState — onExpired may trigger a
    // parent rebuild (e.g. removing this card), which must not happen while
    // this widget's own frame is still building.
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

/// A single digit box holding two countdown/overtime digits — green while
/// time remains, red once the response deadline has passed.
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
