import 'vendor_complaint.dart';

class VendorComplaintsPage {
  const VendorComplaintsPage({
    required this.submissions,
    required this.hasMore,
  });

  final List<VendorComplaint> submissions;
  final bool hasMore;
}
