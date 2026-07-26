import 'package:nowdelivery_vendor_app/core/value_objects.dart';

class FetchVendorComplaintsPageQuery {
  const FetchVendorComplaintsPageQuery({
    required this.page,
    this.perPage = 20,
  });

  final int page;
  final int perPage;
}

class SubmitVendorComplaintCommand {
  const SubmitVendorComplaintCommand({
    required this.name,
    required this.phone,
    required this.email,
    required this.type,
    required this.message,
  });

  final String name;
  final SaudiPhoneNumber phone;
  final EmailAddress email;
  final String type;
  final String message;
}
