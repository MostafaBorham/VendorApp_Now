import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_navigator.dart';

final appNavigatorProvider = Provider<AppNavigator>((ref) {
  return const AppNavigator();
});
