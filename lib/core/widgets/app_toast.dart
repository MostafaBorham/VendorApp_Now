import 'dart:async';

import 'package:flutter/material.dart';

import '../route/app_navigation.dart';
import '../theme/app_colors.dart';
import 'common_text.dart';

/// Visual intent of a toast — drives its color and leading icon.
enum ToastType { success, error }

/// Lightweight, dependency-free toast built on the app's [Overlay].
///
/// The login screen is a bare [Material] (no [Scaffold]), so
/// `ScaffoldMessenger` isn't available — an overlay entry works from anywhere
/// there's a [MaterialApp] above the given context. Only one toast shows at a
/// time: a new one replaces the current entry. Used to surface every login API
/// outcome (success message, validation/credential/server errors) as required.
class AppToast {
  AppToast._();

  static OverlayEntry? _current;

  static void showSuccess(BuildContext context, String message) =>
      _show(context, message, ToastType.success);

  static void showError(BuildContext context, String message) =>
      _show(context, message, ToastType.error);

  /// For callers without a [BuildContext] (session expiry, logout failures).
  static void showGlobalError(String message) {
    final context = rootNavigatorKey.currentContext;
    if (context != null) _show(context, message, ToastType.error);
  }

  static void _show(BuildContext context, String message, ToastType type) {
    if (message.trim().isEmpty) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _dismissCurrent();

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _ToastView(
        message: message,
        type: type,
        onDismissed: () {
          if (identical(_current, entry)) _current = null;
          if (entry.mounted) entry.remove();
        },
      ),
    );
    _current = entry;
    overlay.insert(entry);
  }

  static void _dismissCurrent() {
    final entry = _current;
    _current = null;
    if (entry != null && entry.mounted) entry.remove();
  }
}

class _ToastView extends StatefulWidget {
  const _ToastView({
    required this.message,
    required this.type,
    required this.onDismissed,
  });

  final String message;
  final ToastType type;
  final VoidCallback onDismissed;

  @override
  State<_ToastView> createState() => _ToastViewState();
}

class _ToastViewState extends State<_ToastView>
    with SingleTickerProviderStateMixin {
  static const Duration _visibleFor = Duration(milliseconds: 2800);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOut,
    reverseCurve: Curves.easeIn,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0, -0.4),
    end: Offset.zero,
  ).animate(_fade);

  Timer? _autoDismiss;

  @override
  void initState() {
    super.initState();
    _controller.forward();
    _autoDismiss = Timer(_visibleFor, _dismiss);
  }

  Future<void> _dismiss() async {
    _autoDismiss?.cancel();
    if (!mounted) {
      widget.onDismissed();
      return;
    }
    await _controller.reverse();
    widget.onDismissed();
  }

  @override
  void dispose() {
    _autoDismiss?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isSuccess = widget.type == ToastType.success;
    final background = isSuccess ? AppColors.buttonEnabled : AppColors.danger;
    final icon = isSuccess ? Icons.check_circle_rounded : Icons.error_rounded;

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          child: FadeTransition(
            opacity: _fade,
            child: SlideTransition(
              position: _slide,
              child: Material(
                color: Colors.transparent,
                child: GestureDetector(
                  onTap: _dismiss,
                  child: Container(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x33000000),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(icon, color: AppColors.white, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: CommonText(
                            widget.message,
                            fontSize: 14,
                            weight: FontWeight.w600,
                            color: AppColors.white,
                            maxlines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
