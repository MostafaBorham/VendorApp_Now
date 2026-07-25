/// The 5 categories a vendor may file a new ticket under, matching
/// `StoreVendorSupportTicketRequest`'s `category` whitelist exactly.
enum SupportTicketCategory {
  technical,
  financial,
  ordersAndBanners,
  branchesInventory,
  other;

  /// The backend's own spelling — used as the `category` field when
  /// creating a ticket.
  String get rawValue => switch (this) {
    SupportTicketCategory.technical => 'technical',
    SupportTicketCategory.financial => 'financial',
    SupportTicketCategory.ordersAndBanners => 'orders_and_banners',
    SupportTicketCategory.branchesInventory => 'branches_inventory',
    SupportTicketCategory.other => 'other',
  };

  factory SupportTicketCategory.fromRaw(Object? raw) {
    switch (raw) {
      case 'technical':
        return SupportTicketCategory.technical;
      case 'financial':
        return SupportTicketCategory.financial;
      case 'orders_and_banners':
        return SupportTicketCategory.ordersAndBanners;
      case 'branches_inventory':
        return SupportTicketCategory.branchesInventory;
      case 'other':
      default:
        return SupportTicketCategory.other;
    }
  }
}
