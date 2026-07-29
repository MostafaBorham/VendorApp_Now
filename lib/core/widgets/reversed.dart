import 'package:flutter/material.dart';

/// Mirrors [child] horizontally when the ambient text direction is RTL.
///
/// Reads the direction from the enclosing [Directionality] — which `MaterialApp`
/// derives from its `locale` — so this stays a plain leaf widget with no
/// dependency on app-level state. Pass [applyReverse] to override.
class ReverseWidget extends StatelessWidget {
  const ReverseWidget({super.key, required this.child, this.applyReverse});

  final bool? applyReverse;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reverse =
        applyReverse ?? Directionality.of(context) == TextDirection.rtl;

    return reverse ? Transform.flip(flipX: true, child: child) : child;
  }
}
