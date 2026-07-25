import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/datasources/application_information_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/datasources/legal_content_cache_data_source.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/help_center/data/repositories/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/help_center/domain/exceptions/legal_content_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('LegalContentRepository', () {
    test(
      'stores the latest successful legal content in the local cache',
      () async {
        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            client: MockClient((request) async {
              expect(request.url.path, '/api/v1/application-information');
              expect(request.url.queryParameters['scope'], 'vendor');

              return http.Response(
                jsonEncode({
                  'success': true,
                  'data': {
                    'content': {
                      'privacy': {'ar': 'خصوصية', 'en': 'Privacy text'},
                      'terms': {'ar': 'شروط', 'en': 'Terms text'},
                    },
                  },
                }),
                200,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
          cache: LegalContentCacheDataSource(),
        );

        final content = await repository.fetch();
        final cached = await LegalContentCacheDataSource().read();

        expect(content.privacy.en, 'Privacy text');
        expect(cached?.terms.en, 'Terms text');
      },
    );

    test(
      'falls back to cached legal content when the remote request fails',
      () async {
        final cache = LegalContentCacheDataSource();
        await cache.write(
          const LegalDocumentContent(
            privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
            terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
          ),
        );

        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            client: MockClient((request) async {
              return http.Response('{"message":"server error"}', 500);
            }),
          ),
          cache: cache,
        );

        final content = await repository.fetch();

        expect(content.privacy.en, 'Cached privacy');
        expect(content.terms.ar, 'شروط محلية');
      },
    );

    test(
      'does not fall back to cached content when the backend rejects the request (4xx)',
      () async {
        final cache = LegalContentCacheDataSource();
        await cache.write(
          const LegalDocumentContent(
            privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
            terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
          ),
        );

        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            client: MockClient((request) async {
              return http.Response('{"message":"Not found"}', 404);
            }),
          ),
          cache: cache,
        );

        await expectLater(
          repository.fetch(),
          throwsA(isA<LegalContentException>()),
        );
      },
    );

    test(
      'falls back to cached content when the backend returns a malformed '
      '200 response — a backend-side bug, not a legitimate rejection',
      () async {
        final cache = LegalContentCacheDataSource();
        await cache.write(
          const LegalDocumentContent(
            privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
            terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
          ),
        );

        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            client: MockClient((request) async {
              // 200 OK, but `data` is missing entirely — a response that
              // doesn't parse into the expected shape.
              return http.Response(
                jsonEncode({'success': true}),
                200,
                headers: {'content-type': 'application/json'},
              );
            }),
          ),
          cache: cache,
        );

        final content = await repository.fetch();

        expect(content.privacy.en, 'Cached privacy');
        expect(content.terms.ar, 'شروط محلية');
      },
    );

    test(
      'rethrows the remote exception when no cached content exists',
      () async {
        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            client: MockClient((request) async {
              throw http.ClientException('offline');
            }),
          ),
          cache: LegalContentCacheDataSource(),
        );

        await expectLater(
          repository.fetch(),
          throwsA(
            isA<LegalContentException>().having(
              (error) => error.isNetworkFailure,
              'isNetworkFailure',
              true,
            ),
          ),
        );
      },
    );
  });
}
