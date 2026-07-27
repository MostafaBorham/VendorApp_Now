import 'dart:async';

import 'package:flutter/widgets.dart';

class LifecyclePollingController with WidgetsBindingObserver {
  LifecyclePollingController({
    required this.pollInterval,
    required this.onPoll,
    this.canPoll,
  });

  final Duration pollInterval;
  final Future<void> Function() onPoll;
  final bool Function()? canPoll;

  Timer? _pollTimer;
  bool _attached = false;
  bool _active = false;
  bool _manuallyPaused = false;
  bool _pollInFlight = false;
  bool _resumeAfterLifecycle = false;

  bool get isActive => _active;

  void attach() {
    if (_attached) {
      return;
    }

    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  void detach() {
    if (!_attached) {
      return;
    }

    WidgetsBinding.instance.removeObserver(this);
    _attached = false;
    _resumeAfterLifecycle = false;
    _stop();
  }

  void setActive(bool active, {bool pollNow = true}) {
    _active = active;
    if (!_shouldRun) {
      _stop();
      return;
    }

    _start();
    if (pollNow) {
      unawaited(triggerNow());
    }
  }

  void pause() {
    _manuallyPaused = true;
    _stop();
  }

  void resume({bool pollNow = true}) {
    _manuallyPaused = false;
    if (!_shouldRun) {
      return;
    }

    _start();
    if (pollNow) {
      unawaited(triggerNow());
    }
  }

  Future<void> triggerNow() async {
    if (!_shouldRun || _pollInFlight) {
      return;
    }

    _pollInFlight = true;
    try {
      await onPoll();
    } finally {
      _pollInFlight = false;
    }
  }

  bool get _shouldRun =>
      _active && !_manuallyPaused && (canPoll?.call() ?? true);

  void _start() {
    if (!_shouldRun || _pollTimer != null) {
      return;
    }

    _pollTimer = Timer.periodic(pollInterval, (_) {
      unawaited(triggerNow());
    });
  }

  void _stop() {
    _pollTimer?.cancel();
    _pollTimer = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        if (!_resumeAfterLifecycle) {
          return;
        }
        _resumeAfterLifecycle = false;
        if (_manuallyPaused) {
          return;
        }
        setActive(_active);
        break;
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        if (_pollTimer != null) {
          _resumeAfterLifecycle = true;
          _stop();
        }
        break;
      case AppLifecycleState.detached:
        break;
    }
  }
}
