import '../../domain/exceptions/legal_content_exception.dart';
import '../datasources/application_information_remote_data_source.dart';
import '../models/legal_document_content.dart';

/// Fetches the vendor app's Privacy Policy and Terms & Conditions copy from
/// the backend's Application Information module.
///
/// Unlike `VendorOrdersRepository.fetchOrder`/`fetchTimeline` (which swallow
/// every failure and return null/empty, since those degrade a detail view
/// rather than blank the whole screen), this throws a classified
/// [LegalContentException] — this content IS the whole screen, so
/// [LegalDocumentScreen] needs to tell "you're offline" apart from "the
/// server rejected this" rather than show one generic message for both.
class LegalContentRepository {
  LegalContentRepository({ApplicationInformationRemoteDataSource? remote})
    : _remote = remote ?? ApplicationInformationRemoteDataSource();

  final ApplicationInformationRemoteDataSource _remote;

  Future<LegalDocumentContent> fetch() async {
    final response = await _remote.fetchVendorInformation();

    if (!response.isSuccess) {
      throw LegalContentException(response.statusCode);
    }

    final data = response.body['data'];
    if (data is! Map<String, dynamic>) {
      throw const LegalContentException();
    }

    return LegalDocumentContent.fromJson(data);
  }

  void dispose() => _remote.dispose();
}
