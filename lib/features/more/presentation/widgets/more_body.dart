import 'package:flutter/material.dart';

import 'more_menu_list.dart';

/// Body of the More screen.
///
/// Stacks the store identity header on top of the settings/menu list inside a
/// single scroll view so the content stays reachable on shorter devices.
class MoreBody extends StatelessWidget {
  const MoreBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(child: MoreMenuList());
  }
}
