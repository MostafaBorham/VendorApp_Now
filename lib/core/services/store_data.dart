import 'local_storage.dart';

class StoreData {
  StoreData._();
  static StoreData? _singleton;

  factory StoreData() {
    _singleton ??= StoreData._();
    return _singleton!;
  }

  Future<bool?> get termsAndConditions async =>
      _termsAndConditions ??= await _getTermsAndConditions();

  Future<bool?> get isMember async => _isMember ??= await _getIsMember();

  Future<String?> get clientToken async =>
      _clientToken ??= await _getClientToken();

  Future<String?> get deviceId async => _deviceId ??= await _getDeviceId();

  Future<String?> get currentLocal async =>
      _currentLocal ??= await _getCurrentLocal();

  String? _clientToken;

  bool? _termsAndConditions;
  bool? _isMember;

  String? _deviceId;

  String? _currentLocal;

  Future<bool> hasCachedToken() async {
    return await LocalStorageService().hasCachedToken();
  }

  Future<bool> hasVendorDashboardSession() async {
    return await LocalStorageService().hasVendorDashboardSession();
  }

  Future<bool> hasIsMember() async {
    return await LocalStorageService().hasIsMember();
  }

  Future<bool> hasCachedCurrentLocal() async {
    return await LocalStorageService().hasCachedCurrentLocal();
  }

  Future<bool> hasCachedApprovalForTermsAndConditions() async {
    return await LocalStorageService().hasCachedApprovalForTermsAndConditions();
  }

  set setRunTimeClientToken(String clientToken) {
    if (clientToken.isNotEmpty) {
      _clientToken = clientToken;
    }
  }

  set setRunTimeTermsAndConditions(bool name) {
    _termsAndConditions = name;
  }

  set setRunTimeIsPartnerValue(String deviceId) {
    _deviceId = deviceId;
  }

  set setRunTimeCurrentLocal(String currentLocal) {
    if (currentLocal.isNotEmpty) {
      _currentLocal = currentLocal;
    }
  }

  void resetRunTimeData() {
    _clientToken = null;
    _termsAndConditions = null;
    _currentLocal = null;
    _deviceId = null;
    _isMember = null;
  }

  Future<bool?> _getTermsAndConditions() async {
    return await LocalStorageService().getTermsAndConditions();
  }

  Future<void> storeTermsAndConditions(bool? termsAndConditions) async {
    if (termsAndConditions != null) {
      try {
        await LocalStorageService().storeTermsAndConditions(termsAndConditions);
      } on Exception {
        rethrow;
      }
    }
  }

  Future<bool?> _getIsMember() async {
    return await LocalStorageService().getIsMember();
  }

  Future<void> storeIsMember(bool? isMember) async {
    if (isMember != null) {
      try {
        await LocalStorageService().storeIsMember(isMember);
      } on Exception {
        rethrow;
      }
    }
  }

  Future<String?> _getCurrentLocal() async {
    return await LocalStorageService().getCurrentLocal();
  }

  Future<void> storeCurrentLocal() async {
    if (_currentLocal != null) {
      try {
        await LocalStorageService().storeCurrentLocal(_currentLocal!);
      } on Exception {
        rethrow;
      }
    }
  }

  Future<void> storeClientToken(String clientToken) async {
    try {
      await LocalStorageService().storeClientToken(clientToken);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> _getClientToken() async {
    return await LocalStorageService().getClientToken();
  }

  Future<String?> get dashboardActorType async =>
      await LocalStorageService().getDashboardActorType();

  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  }) async {
    _clientToken = token;
    await LocalStorageService().storeDashboardSession(
      token: token,
      actorType: actorType,
    );
  }

  Future<void> storeDeviceId(String deviceId) async {
    try {
      await LocalStorageService().storeDeviceId(deviceId);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> _getDeviceId() async {
    return await LocalStorageService().getDeviceId();
  }

  Future<void> deleteAllData() async {
    resetRunTimeData();
    await LocalStorageService().deleteAllData();
  }

  Future<void> deletaAllData() async {
    await deleteAllData();
  }
}
