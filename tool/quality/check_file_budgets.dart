import 'dart:convert';
import 'dart:io';

void main() {
  final configFile = File('tool/quality/file_complexity_budgets.json');
  if (!configFile.existsSync()) {
    stderr.writeln('Missing budgets config: ${configFile.path}');
    exitCode = 1;
    return;
  }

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

  if (violations.isEmpty) {
    stdout.writeln('All file complexity budgets passed.');
    return;
  }

  stderr.writeln('File complexity budget violations:');
  for (final violation in violations) {
    stderr.writeln('- $violation');
  }
  exitCode = 1;
}
