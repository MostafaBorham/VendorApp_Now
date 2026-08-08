import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final runtimeFiles = _dartFilesUnder('lib');
  final featureFiles = _dartFilesUnder('lib/features');

  final presentationFiles = _under(featureFiles, '/presentation/');
  final applicationFiles = _under(featureFiles, '/application/');
  final useCaseFiles = _under(featureFiles, '/domain/usecases/');
  final domainModelFiles = [
    ..._under(featureFiles, '/domain/entities/'),
    ..._dartFilesUnder('lib/core/models'),
  ];
  final dataFiles = _under(featureFiles, '/data/');
  final screenAndWidgetFiles = [
    ..._under(featureFiles, '/presentation/screens/'),
    ..._under(featureFiles, '/presentation/widgets/'),
  ];
  final authScreenFiles = _dartFilesUnder('lib/features/auth/presentation/screens');

  // Every rule below is a "no file matches this bad pattern" assertion, which
  // also passes when the scanned set is empty. These filters were previously
  // written with Windows separators, so on macOS/Linux they matched nothing and
  // ten rules passed while checking nothing at all. Assert the inputs first —
  // a broken scanner must fail loudly instead of reporting success.
  test('scanners match files (guards against silently checking nothing)', () {
    expect(runtimeFiles, isNotEmpty, reason: 'lib/');
    expect(featureFiles, isNotEmpty, reason: 'lib/features/');
    expect(presentationFiles, isNotEmpty, reason: '**/presentation/**');
    expect(applicationFiles, isNotEmpty, reason: '**/application/**');
    expect(useCaseFiles, isNotEmpty, reason: '**/domain/usecases/**');
    expect(domainModelFiles, isNotEmpty, reason: '**/domain/entities/**');
    expect(dataFiles, isNotEmpty, reason: '**/data/**');
    expect(
      screenAndWidgetFiles,
      isNotEmpty,
      reason: '**/presentation/screens|widgets/**',
    );
    expect(authScreenFiles, isNotEmpty, reason: 'auth/presentation/screens/');
  });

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
    final violations = _filesMatchingPattern(
      presentationFiles,
      RegExp(r'(read|watch)\([^)]*RepositoryProvider'),
    );

    expect(
      violations,
      isEmpty,
      reason: 'Presentation should go through application services/use cases.',
    );
  });

  test('presentation never reads service providers directly', () {
    final violations = _filesMatchingPattern(
      presentationFiles,
      RegExp(r'(read|watch)\([^)]*ServiceProvider'),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation should depend on focused use cases, not broad '
          'service providers.',
    );
  });

  test('presentation never constructs repositories directly', () {
    final violations = _filesMatchingPattern(
      presentationFiles,
      RegExp(
        r'Vendor(Auth|Orders|Products|Complaints|SupportTickets)RepositoryImpl\(',
      ),
    );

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
    final violations = _filesMatchingPattern(
      applicationFiles,
      RegExp(r'Map<String,\s*dynamic>'),
    );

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
      final violations = _filesMatchingPattern(
        useCaseFiles,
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
    final violations = _filesMatchingPattern(
      domainModelFiles,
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
    final violations = _filesMatchingPattern(
      dataFiles,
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

  test('auth presentation screens use typed route args instead of raw maps', () {
    final violations = _filesMatchingPattern(
      authScreenFiles,
      RegExp(
        r'ModalRoute\.of\(context\)\?\.settings\.arguments|'
        r'settings\.arguments as Map<String,\s*dynamic>',
      ),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Auth presentation screens should consume typed route args objects, '
          'not raw Map payloads from RouteSettings.',
    );
  });

  test('presentation screens and widgets keep named-route navigation and global '
      'side effects inside coordinators', () {
    final violations = _filesMatchingPattern(
      screenAndWidgetFiles,
      RegExp(
        r'\bpushNamedAndRemoveUntil\b|\bpushNamed\b|'
        r'rootScaffoldMessengerKey|showDialog\(',
      ),
    );

    expect(
      violations,
      isEmpty,
      reason:
          'Presentation screens/widgets should delegate named-route '
          'navigation, dialogs, and global snackbars to coordinators.',
    );
  });
}

/// Lists Dart files under [relativeRoot] with separators normalized to `/`, so
/// path filters behave identically on Windows and POSIX hosts.
List<String> _dartFilesUnder(String relativeRoot) {
  return Directory(relativeRoot)
      .listSync(recursive: true)
      .whereType<File>()
      .map((file) => file.path.replaceAll(r'\', '/'))
      .where((path) => path.endsWith('.dart'))
      .toList()
    ..sort();
}

List<String> _under(Iterable<String> files, String segment) {
  return files.where((path) => path.contains(segment)).toList();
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
