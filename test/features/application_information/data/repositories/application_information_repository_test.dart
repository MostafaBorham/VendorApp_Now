import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nowdelivery_vendor_app/core/models/localized_text.dart';
import 'package:nowdelivery_vendor_app/core/network/network_connectivity.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/faq.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/datasources/application_information_remote_data_source.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/datasources/application_information_cache_data_source.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/entities/application_information.dart';
import 'package:nowdelivery_vendor_app/features/application_information/data/repositories/application_information_repository_impl.dart';
import 'package:nowdelivery_vendor_app/features/application_information/domain/exceptions/application_information_exception.dart';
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

  group('ApplicationInformationRepositoryImpl', () {
    test(
      'stores the latest successful legal content in the local cache',
      () async {
        final repository = ApplicationInformationRepositoryImpl(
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
          cache: ApplicationInformationCacheDataSource(),
        );

        final content = await repository.fetch();
        final cached = await ApplicationInformationCacheDataSource().read();

        expect(content.privacy.en, 'Privacy text');
        expect(cached?.terms.en, 'Terms text');
      },
    );

    test('stores and restores the faqs list itself through the local cache, '
        'not just privacy/terms', () async {
      final repository = ApplicationInformationRepositoryImpl(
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
        cache: ApplicationInformationCacheDataSource(),
      );

      await repository.fetch();
      final cached = await ApplicationInformationCacheDataSource().read();

      expect(cached?.faqs, hasLength(1));
      expect(cached?.faqs.single.id, 1);
      expect(cached?.faqs.single.question.en, 'How do I track my order?');
      expect(cached?.faqs.single.answer.ar, 'من التطبيق.');
    });

    test(
      'falls back to cached legal content only for transport failures',
      () async {
        final cache = ApplicationInformationCacheDataSource();
        await cache.write(
          const ApplicationInformation(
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

        final repository = ApplicationInformationRepositoryImpl(
          remote: ApplicationInformationRemoteDataSource(
            connectivity: const _AlwaysOnline(),
            client: MockClient((request) async {
              throw http.ClientException('offline');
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

    test('does not hide a backend 4xx behind cached legal content', () async {
      final cache = ApplicationInformationCacheDataSource();
      await cache.write(
        const ApplicationInformation(
          privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
          terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
        ),
      );

      final repository = ApplicationInformationRepositoryImpl(
        remote: ApplicationInformationRemoteDataSource(
          connectivity: const _AlwaysOnline(),
          client: MockClient((request) async {
            return http.Response('{"message":"Not found"}', 404);
          }),
        ),
        cache: cache,
      );

      await expectLater(
        repository.fetch(),
        throwsA(
          isA<ApplicationInformationException>().having(
            (error) => error.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test(
      'still throws on a 4xx when there is no cached content to fall back to',
      () async {
        final repository = ApplicationInformationRepositoryImpl(
          remote: ApplicationInformationRemoteDataSource(
            connectivity: const _AlwaysOnline(),
            client: MockClient((request) async {
              return http.Response('{"message":"Not found"}', 404);
            }),
          ),
          cache: ApplicationInformationCacheDataSource(),
        );

        await expectLater(
          repository.fetch(),
          throwsA(isA<ApplicationInformationException>()),
        );
      },
    );

    test(
      'does not hide a malformed 200 response behind cached legal content',
      () async {
        final cache = ApplicationInformationCacheDataSource();
        await cache.write(
          const ApplicationInformation(
            privacy: LocalizedText(ar: 'نسخة محلية', en: 'Cached privacy'),
            terms: LocalizedText(ar: 'شروط محلية', en: 'Cached terms'),
          ),
        );

        final repository = ApplicationInformationRepositoryImpl(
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

        await expectLater(
          repository.fetch(),
          throwsA(
            isA<ApplicationInformationException>().having(
              (error) => error.isServerFailure,
              'isServerFailure',
              true,
            ),
          ),
        );
      },
    );

    test(
      'rethrows the remote exception when no cached content exists',
      () async {
        final repository = ApplicationInformationRepositoryImpl(
          remote: ApplicationInformationRemoteDataSource(
            connectivity: const _AlwaysOnline(),
            client: MockClient((request) async {
              throw http.ClientException('offline');
            }),
          ),
          cache: ApplicationInformationCacheDataSource(),
        );

        await expectLater(
          repository.fetch(),
          throwsA(
            isA<ApplicationInformationException>().having(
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
