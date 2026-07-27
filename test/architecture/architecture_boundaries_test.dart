import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final presentationFiles = _dartFilesUnder(
    'lib/features',
  ).where((path) => path.contains(r'\presentation\'));

  test(
    'presentation never imports the central app_providers barrel directly',
    () {
      final violations = _filesContaining(
        presentationFiles,
        "core/di/app_providers.dart",
      );

      expect(
        violations,
        isEmpty,
        reason:
            'Presentation must depend on feature-scoped providers/use cases, '
            'not the central DI barrel.',
      );
    },
  );

  test('presentation never imports data models directly', () {
    final violations = _filesContaining(presentationFiles, 'data/models');

    expect(
      violations,
      isEmpty,
      reason: 'Presentation must consume domain/application models only.',
    );
  });

  test('presentation never imports concrete data repositories directly', () {
    final violations = _filesMatchingPattern(
      presentationFiles,
      RegExp("import\\s+['\\\"].*data/repositories/"),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation should depend on repository contracts or use cases, '
          'never concrete data repositories.',
    );
  });

  test('presentation never reads repository providers directly', () {
    final violations = <String>[];
    final repositoryProviderPattern = RegExp(
      r'(read|watch)\([^)]*RepositoryProvider',
    );

    for (final path in presentationFiles) {
      final content = File(path).readAsStringSync();
      if (repositoryProviderPattern.hasMatch(content)) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason: 'Presentation should go through application services/use cases.',
    );
  });

  test('presentation never reads service providers directly', () {
    final violations = <String>[];
    final serviceProviderPattern = RegExp(
      r'(read|watch)\([^)]*ServiceProvider',
    );

    for (final path in presentationFiles) {
      final content = File(path).readAsStringSync();
      if (serviceProviderPattern.hasMatch(content)) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation should depend on focused use cases, not broad '
          'service providers.',
    );
  });

  test('presentation never constructs repositories directly', () {
    final violations = <String>[];
    final repositoryConstructionPattern = RegExp(
      r'Vendor(Auth|Orders|Products|Complaints|SupportTickets)Repository\(',
    );

    for (final path in presentationFiles) {
      final content = File(path).readAsStringSync();
      if (repositoryConstructionPattern.hasMatch(content)) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Repository construction belongs to DI/application, not presentation.',
    );
  });

  test(
    'runtime code no longer imports the legacy data session-store contract',
    () {
      final runtimeFiles = _dartFilesUnder('lib');
      final violations = _filesContaining(
        runtimeFiles,
        'features/auth/data/contracts/vendor_session_store.dart',
      );

      expect(
        violations,
        isEmpty,
        reason:
            'Runtime code must depend on the domain contract, not the legacy '
            'data-layer re-export.',
      );
    },
  );

  test('application avoids raw Map payloads', () {
    final files = _dartFilesUnder(
      'lib/features',
    ).where((path) => path.contains(r'\application\'));

    final violations = <String>[];
    final rawMapPattern = RegExp(r'Map<String,\s*dynamic>');

    for (final path in files) {
      final content = File(path).readAsStringSync();
      if (rawMapPattern.hasMatch(content)) {
        violations.add(path);
      }
    }

    expect(
      violations,
      isEmpty,
      reason:
          'Raw transport payloads must stay in data-layer parsing code, not '
          'application.',
    );
  });

  test(
    'domain use cases depend on repository contracts, not data repositories',
    () {
      final files = _dartFilesUnder(
        'lib/features',
      ).where((path) => path.contains(r'\domain\usecases\'));

      final violations = _filesMatchingPattern(
        files,
        RegExp("import\\s+['\\\"].*data/repositories/"),
      );

      expect(
        violations,
        isEmpty,
        reason:
            'Use cases should depend on domain contracts so application '
            'policies stay decoupled from data implementations.',
      );
    },
  );

  test('domain and shared models avoid transport serialization helpers', () {
    final files = [
      ..._dartFilesUnder(
        'lib/features',
      ).where((path) => path.contains(r'\domain\models\')),
      ..._dartFilesUnder('lib/core/models'),
    ];

    final violations = _filesMatchingPattern(
      files,
      RegExp(r'\b(fromJson|toJson|listFromJson|listToJson)\b'),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Transport parsing belongs to data-layer mappers, not domain/shared '
          'models.',
    );
  });

  test('data never imports presentation', () {
    final files = _dartFilesUnder(
      'lib/features',
    ).where((path) => path.contains(r'\data\'));

    final violations = _filesMatchingPattern(
      files,
      RegExp("import\\s+['\\\"].*presentation/"),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Data must stay independent from presentation to preserve feature '
          'layering and testability.',
    );
  });

  test('auth presentation pages use typed route args instead of raw maps', () {
    final files = _dartFilesUnder('lib/features/auth/presentation/pages');

    final violations = _filesMatchingPattern(
      files,
      RegExp(
        r'ModalRoute\.of\(context\)\?\.settings\.arguments|'
        r'settings\.arguments as Map<String,\s*dynamic>',
      ),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Auth presentation pages should consume typed route args objects, '
          'not raw Map payloads from RouteSettings.',
    );
  });

  test('presentation pages and widgets keep named-route navigation and global '
      'side effects inside coordinators', () {
    final files = _dartFilesUnder('lib/features').where(
      (path) =>
          path.contains(r'\presentation\pages\') ||
          path.contains(r'\presentation\widgets\'),
    );

    final violations = _filesMatchingPattern(
      files,
      RegExp(
        r'\bpushNamedAndRemoveUntil\b|\bpushNamed\b|'
        r'rootScaffoldMessengerKey|showDialog\(',
      ),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation pages/widgets should delegate named-route '
          'navigation, dialogs, and global snackbars to coordinators.',
    );
  });
}

List<String> _dartFilesUnder(String relativeRoot) {
  return Directory(relativeRoot)
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path)
      .where((path) => path.endsWith('.dart'))
      .toList()
    ..sort();
}

List<String> _filesContaining(Iterable<String> files, String needle) {
  final matches = <String>[];
  for (final path in files) {
    final content = File(path).readAsStringSync();
    if (content.contains(needle)) {
      matches.add(path);
    }
  }
  return matches;
}

List<String> _filesMatchingPattern(Iterable<String> files, RegExp pattern) {
  final matches = <String>[];
  for (final path in files) {
    final content = File(path).readAsStringSync();
    if (pattern.hasMatch(content)) {
      matches.add(path);
    }
  }
  return matches;
}
