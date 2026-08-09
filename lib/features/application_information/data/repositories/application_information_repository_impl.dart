import '../../domain/repositories/application_information_repository.dart';
import '../../domain/exceptions/application_information_exception.dart';
import '../datasources/application_information_remote_data_source.dart';
import '../datasources/application_information_cache_data_source.dart';
import '../../domain/entities/application_information.dart';
import '../mappers/application_information_payload_mapper.dart';

class ApplicationInformationRepositoryImpl
    implements ApplicationInformationRepository {
  ApplicationInformationRepositoryImpl({
    ApplicationInformationRemoteDataSource? remote,
    ApplicationInformationCacheDataSource? cache,
  }) : _remote = remote ?? ApplicationInformationRemoteDataSource(),
       _cache = cache ?? ApplicationInformationCacheDataSource();

  final ApplicationInformationRemoteDataSource _remote;
  final ApplicationInformationCacheDataSource _cache;

  @override
  Future<ApplicationInformation> fetch() async {
    try {
      final response = await _remote.fetchVendorInformation();

      if (!response.isSuccess) {
        throw ApplicationInformationException(response.statusCode);
      }

      final data = response.body['data'];
      if (data is! Map<String, dynamic>) {
        throw const ApplicationInformationException();
      }

      final content = ApplicationInformationPayloadMapper.fromMap(data);
      await _cache.write(content);
      return content;
    } on ApplicationInformationException catch (error) {
      if (!error.isNetworkFailure) {
        rethrow;
      }

      final cachedContent = await _cache.read();
      if (cachedContent != null) {
        return cachedContent;
      }

      rethrow;
    }
  }

  @override
  Future<void> prefetch() async {
    try {
      await fetch();
    } catch (_) {}
  }
}
