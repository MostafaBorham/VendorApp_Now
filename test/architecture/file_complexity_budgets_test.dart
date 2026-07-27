import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tracked files stay within their complexity budgets', () {
    final configFile = File('tool/quality/file_complexity_budgets.json');
    expect(
      configFile.existsSync(),
      isTrue,
      reason: 'Missing file complexity budgets config.',
    );

    final config = jsonDecode(configFile.readAsStringSync()) as Map<String, dynamic>;
    final budgets = (config['budgets'] as List<dynamic>).cast<Map<String, dynamic>>();

    final violations = <String>[];
    for (final budget in budgets) {
      final relativePath = budget['path'] as String;
      final maxLines = budget['max_lines'] as int;
      final file = File(relativePath);
      if (!file.existsSync()) {
        violations.add('$relativePath is missing.');
        continue;
      }

      final lines = file.readAsLinesSync().length;
      if (lines > maxLines) {
        violations.add(
          '$relativePath has $lines lines, which exceeds the budget of $maxLines.',
        );
      }
    }

    expect(
      violations,
      isEmpty,
      reason: violations.join('\n'),
    );
  });
}
