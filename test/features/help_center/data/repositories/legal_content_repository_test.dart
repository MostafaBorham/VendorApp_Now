import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/datasources/application_information_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/repositories/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/help_center/domain/exceptions/legal_content_exception.dart';

LegalContentRepository _repositoryWith(http.Client client) {
  return LegalContentRepository(
    remote: ApplicationInformationRemoteDataSource(client: client),
  );
}

void main() {
  test('a successful response parses into the vendor-scope content', () async {
    Uri? requestedUri;

    final repository = _repositoryWith(
      MockClient((request) async {
        requestedUri = request.url;
        return http.Response(
          jsonEncode({
            'data': {
              'content': {
                'privacy': {'ar': 'خصوصية', 'en': 'Privacy'},
                'terms': {'ar': 'شروط', 'en': 'Terms'},
              },
            },
          }),
          200,
          // http.Response picks its body encoding from the Content-Type
          // header — it defaults to Latin-1, which can't hold Arabic, unless
          // told this is JSON (which it decodes as UTF-8).
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    final content = await repository.fetch();

    expect(content.privacy.en, 'Privacy');
    expect(content.terms.ar, 'شروط');
    expect(requestedUri?.queryParameters['scope'], 'vendor');
  });

  test(
    'a 5xx response throws a LegalContentException classified as a server '
    'failure',
    () async {
      final repository = _repositoryWith(
        MockClient((request) async => http.Response('', 500)),
      );

      await expectLater(
        repository.fetch(),
        throwsA(
          isA<LegalContentException>().having(
            (e) => e.kind,
            'kind',
            LegalContentFailureKind.server,
          ),
        ),
      );
    },
  );

  test(
    'a non-5xx failure status throws a LegalContentException classified as '
    'unknown, not network',
    () async {
      final repository = _repositoryWith(
        MockClient((request) async => http.Response('', 404)),
      );

      await expectLater(
        repository.fetch(),
        throwsA(
          isA<LegalContentException>()
              .having((e) => e.kind, 'kind', LegalContentFailureKind.unknown)
              .having((e) => e.isNetworkFailure, 'isNetworkFailure', isFalse),
        ),
      );
    },
  );

  test(
    'a transport failure (offline/DNS/timeout) throws a LegalContentException '
    'classified as a network failure',
    () async {
      final repository = _repositoryWith(
        MockClient((request) async {
          throw http.ClientException('Failed host lookup');
        }),
      );

      await expectLater(
        repository.fetch(),
        throwsA(
          isA<LegalContentException>().having(
            (e) => e.isNetworkFailure,
            'isNetworkFailure',
            isTrue,
          ),
        ),
      );
    },
  );

  test(
    'a 200 response with no usable "data" object throws rather than '
    'returning a blank/garbage content object',
    () async {
      final repository = _repositoryWith(
        MockClient((request) async => http.Response(jsonEncode({}), 200)),
      );

      await expectLater(
        repository.fetch(),
        throwsA(isA<LegalContentException>()),
      );
    },
  );

  test(
    'a 200 response with a non-JSON body throws rather than crashing on '
    'decode',
    () async {
      final repository = _repositoryWith(
        MockClient((request) async => http.Response('<html>not json</html>', 200)),
      );

      await expectLater(
        repository.fetch(),
        throwsA(isA<LegalContentException>()),
      );
    },
  );
}
