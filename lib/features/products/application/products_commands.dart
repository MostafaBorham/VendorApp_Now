class FetchVendorProductsQuery {
  const FetchVendorProductsQuery({this.forceRefresh = false});

  final bool forceRefresh;
}

class SetProductAvailabilityCommand {
  const SetProductAvailabilityCommand({
    required this.slug,
    required this.lockVersion,
    required this.isAvailable,
  });

  final String slug;
  final int lockVersion;
  final bool isAvailable;
}
