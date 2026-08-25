abstract interface class VendorSessionStore {
  Future<String?> getClientToken();

  Future<String?> getDashboardActorType();

  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  });

  Future<void> deleteDashboardSession();

  Future<void> storeFcmDeviceToken(String token);

  Future<String?> storedFcmDeviceTokenOrNull();

  Future<void> clearFcmDeviceToken();
}
