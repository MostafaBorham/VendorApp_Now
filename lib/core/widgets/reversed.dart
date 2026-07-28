import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants/enums.dart';
import '../l10n/local.dart';

class ReverseWidget extends ConsumerWidget {
  const ReverseWidget({super.key, required this.child, this.applyReverse});

  final bool? applyReverse;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return applyReverse ??
            ref.watch(appLocalizationProvider).requireValue.lang ==
                AppLanguages.ar
        ? Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scale(-1.0, 1.0),
            child: child,
          )
        : child;
  }
}
