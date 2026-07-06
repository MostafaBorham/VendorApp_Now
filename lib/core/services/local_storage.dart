import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String _clientTokenKey = 'client_token';
  static const String _dashboardActorTypeKey = 'vendor_dashboard_actor_type';
  static const String _termsAndConditionsApproval = 'termsAndConditions';
  static const String _deviceId = 'device_id';
  static const String _isMember = 'isMember';
  static const String _currentLocal = 'current_local';

  static LocalStorageService? _localStorageService;

  LocalStorageService._();

  factory LocalStorageService() {
    _localStorageService ??= LocalStorageService._();
    return _localStorageService!;
  }

  Future<bool> hasCachedToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.containsKey(_clientTokenKey);
  }

  Future<bool> hasVendorDashboardSession() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    final token = pref.getString(_clientTokenKey);
    final actorType = pref.getString(_dashboardActorTypeKey);

    return token != null && token.isNotEmpty && actorType == 'vendor';
  }

  Future<bool> hasIsMember() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.containsKey(_isMember);
  }

  Future<bool> hasCachedCurrentLocal() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.containsKey(_currentLocal);
  }

  Future<bool> hasCachedApprovalForTermsAndConditions() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.containsKey(_termsAndConditionsApproval);
  }

  Future<void> storeTermsAndConditions(bool termsAndConditions) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setBool(_termsAndConditionsApproval, termsAndConditions);
    } on Exception {
      rethrow;
    }
  }

  Future<bool?> getTermsAndConditions() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getBool(_termsAndConditionsApproval);
  }

  Future<void> storeIsMember(bool isMember) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setBool(_isMember, isMember);
    } on Exception {
      rethrow;
    }
  }

  Future<bool?> getIsMember() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getBool(_isMember);
  }

  Future<void> storeClientToken(String clientToken) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setString(_clientTokenKey, clientToken);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getClientToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_clientTokenKey);
  }

  Future<void> storeDashboardActorType(String actorType) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setString(_dashboardActorTypeKey, actorType);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getDashboardActorType() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_dashboardActorTypeKey);
  }

  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  }) async {
    await storeClientToken(token);
    await storeDashboardActorType(actorType);
  }

  Future<void> storeDeviceId(String deviceId) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setString(_deviceId, deviceId);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getDeviceId() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_deviceId);
  }

  Future<void> storeCurrentLocal(String currentLocal) async {
    try {
      final SharedPreferences pref = await SharedPreferences.getInstance();
      await pref.setString(_currentLocal, currentLocal);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getCurrentLocal() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    return pref.getString(_currentLocal);
  }

  Future<void> deleteAllData() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await pref.remove(_clientTokenKey);
    await pref.remove(_dashboardActorTypeKey);
    await pref.remove(_deviceId);
    await pref.remove(_isMember);
  }
}
