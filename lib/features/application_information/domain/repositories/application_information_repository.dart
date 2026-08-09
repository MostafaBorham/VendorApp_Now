import '../entities/application_information.dart';

abstract interface class ApplicationInformationRepository {
  Future<ApplicationInformation> fetch();
  Future<void> prefetch();
}
