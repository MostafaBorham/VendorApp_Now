import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/network/network_connectivity.dart';
import 'package:nowdelivery_vendor_app/features/faq/domain/models/faq.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/data/datasources/application_information_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/data/datasources/legal_content_cache_data_source.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/models/legal_document_content.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/data/repositories/legal_content_repository.dart';
import 'package:nowdelivery_vendor_app/features/legal_document/domain/exceptions/legal_content_exception.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// `connectivity_plus` has no platform-channel implementation under
/// `flutter test` — every [ApplicationInformationRemoteDataSource] below
/// is given this instead of the real device check, so these tests exercise
/// [MockClient] the same way they did before `requireOnline` existed.
class _AlwaysOnline implements NetworkConnectivity {
  const _AlwaysOnline();

  @override
  Future<bool> get isOnline async => true;
}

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
            connectivity: const _AlwaysOnline(),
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

    test('stores and restores the faqs list itself through the local cache, '
        'not just privacy/terms', () async {
      final repository = LegalContentRepository(
        remote: ApplicationInformationRemoteDataSource(
          connectivity: const _AlwaysOnline(),
          client: MockClient((request) async {
            return http.Response(
              jsonEncode({
                'success': true,
                'data': {
                  'content': {
                    'privacy': {'ar': 'خصوصية', 'en': 'Privacy text'},
                    'terms': {'ar': 'شروط', 'en': 'Terms text'},
                  },
                  'faqs': [
                    {
                      'id': 1,
                      'question': {
                        'ar': 'كيف أتتبع طلبي؟',
                        'en': 'How do I track my order?',
                      },
                      'answer': {'ar': 'من التطبيق.', 'en': 'From the app.'},
                    },
                  ],
                },
              }),
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        ),
        cache: LegalContentCacheDataSource(),
      );

      await repository.fetch();
      final cached = await LegalContentCacheDataSource().read();

      expect(cached?.faqs, hasLength(1));
      expect(cached?.faqs.single.id, 1);
      expect(cached?.faqs.single.question.en, 'How do I track my order?');
      expect(cached?.faqs.single.answer.ar, 'من التطبيق.');
    });

    test(
      'falls back to cached legal content when the remote request fails',
      () async {
        final cache = LegalContentCacheDataSource();
        await cache.write(
          const LegalDocumentContent(
            privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
            terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
            faqs: [
              Faq(
                id: 7,
                question: LocalizedText(ar: 'سؤال محلي', en: 'Cached question'),
                answer: LocalizedText(ar: 'إجابة محلية', en: 'Cached answer'),
              ),
            ],
          ),
        );

        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            connectivity: const _AlwaysOnline(),
            client: MockClient((request) async {
              return http.Response('{"message":"server error"}', 500);
            }),
          ),
          cache: cache,
        );

        final content = await repository.fetch();

        expect(content.privacy.en, 'Cached privacy');
        expect(content.faqs, hasLength(1));
        expect(content.faqs.single.question.en, 'Cached question');
        expect(content.terms.ar, 'شروط محلية');
      },
    );

    test('falls back to cached content even when the backend rejects the '
        'request (4xx) — a persistent 4xx (e.g. a mis-scoped request shipped '
        'in a release) should not strand a vendor with a cached copy behind '
        'an error screen forever', () async {
      final cache = LegalContentCacheDataSource();
      await cache.write(
        const LegalDocumentContent(
          privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
          terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
        ),
      );

      final repository = LegalContentRepository(
        remote: ApplicationInformationRemoteDataSource(
          connectivity: const _AlwaysOnline(),
          client: MockClient((request) async {
            return http.Response('{"message":"Not found"}', 404);
          }),
        ),
        cache: cache,
      );

      final content = await repository.fetch();

      expect(content.privacy.en, 'Cached privacy');
      expect(content.terms.ar, 'شروط محلية');
    });

    test(
      'still throws on a 4xx when there is no cached content to fall back to',
      () async {
        final repository = LegalContentRepository(
          remote: ApplicationInformationRemoteDataSource(
            connectivity: const _AlwaysOnline(),
            client: MockClient((request) async {
              return http.Response('{"message":"Not found"}', 404);
            }),
          ),
          cache: LegalContentCacheDataSource(),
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
            connectivity: const _AlwaysOnline(),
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
            connectivity: const _AlwaysOnline(),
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
