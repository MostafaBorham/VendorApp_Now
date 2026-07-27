import 'dart:async';

import 'package:flutter/widgets.dart';

/// Centralizes search-field debounce behavior for list screens.
class DebouncedTextQueryController {
  DebouncedTextQueryController({
    this.debounceDuration = const Duration(milliseconds: 300),
    this.onQueryChanged,
  });

  final Duration debounceDuration;
  final FutureOr<void> Function(String query)? onQueryChanged;
  final TextEditingController textController = TextEditingController();
  final ValueNotifier<String> queryNotifier = ValueNotifier<String>('');

  Timer? _debounceTimer;

  String get query => queryNotifier.value;

  void onTextChanged(String value) {
    _debounceTimer?.cancel();

    if (value.isEmpty) {
      _publish('');
      return;
    }

    _debounceTimer = Timer(debounceDuration, () => _publish(value));
  }

  void reset({bool clearText = true}) {
    _debounceTimer?.cancel();
    if (clearText && textController.text.isNotEmpty) {
      textController.clear();
    }
    _publish('');
  }

  void _publish(String value) {
    queryNotifier.value = value;
    onQueryChanged?.call(value);
  }

  void dispose() {
    _debounceTimer?.cancel();
    textController.dispose();
    queryNotifier.dispose();
  }
}
