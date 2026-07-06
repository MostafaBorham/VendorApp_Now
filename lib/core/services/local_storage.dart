import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/data/contracts/vendor_session_store.dart';

class LocalStorageService implements VendorSessionStore {
  static const String _clientTokenKey = 'client_token';
  static const String _dashboardActorTypeKey = 'vendor_dashboard_actor_type';
  static const String _termsAndConditionsApproval = 'termsAndConditions';
  static const String _deviceId = 'device_id';
  static const String _isMember = 'isMember';
  static const String _currentLocal = 'current_local';

  static LocalStorageService? _localStorageService;
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  LocalStorageService._();

  factory LocalStorageService() {
    _localStorageService ??= LocalStorageService._();
    return _localStorageService!;
  }

  Future<bool> hasCachedToken() async {
    final token = await getClientToken();
    return token != null && token.isNotEmpty;
  }

  Future<bool> hasVendorDashboardSession() async {
    final token = await getClientToken();
    final actorType = await getDashboardActorType();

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
      await _secureStorage.write(key: _clientTokenKey, value: clientToken);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getClientToken() async {
    final secureToken = await _secureStorage.read(key: _clientTokenKey);
    if (secureToken != null && secureToken.isNotEmpty) {
      return secureToken;
    }

    final SharedPreferences pref = await SharedPreferences.getInstance();
    final legacyToken = pref.getString(_clientTokenKey);

    if (legacyToken != null && legacyToken.isNotEmpty) {
      await _secureStorage.write(key: _clientTokenKey, value: legacyToken);
      await pref.remove(_clientTokenKey);
    }

    return legacyToken;
  }

  Future<void> storeDashboardActorType(String actorType) async {
    try {
      await _secureStorage.write(key: _dashboardActorTypeKey, value: actorType);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getDashboardActorType() async {
    final secureActorType = await _secureStorage.read(
      key: _dashboardActorTypeKey,
    );
    if (secureActorType != null && secureActorType.isNotEmpty) {
      return secureActorType;
    }

    final SharedPreferences pref = await SharedPreferences.getInstance();
    final legacyActorType = pref.getString(_dashboardActorTypeKey);

    if (legacyActorType != null && legacyActorType.isNotEmpty) {
      await _secureStorage.write(
        key: _dashboardActorTypeKey,
        value: legacyActorType,
      );
      await pref.remove(_dashboardActorTypeKey);
    }

    return legacyActorType;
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
    await deleteDashboardSession();
    await pref.remove(_deviceId);
    await pref.remove(_isMember);
  }

  Future<void> deleteDashboardSession() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await _secureStorage.delete(key: _clientTokenKey);
    await _secureStorage.delete(key: _dashboardActorTypeKey);
    await pref.remove(_clientTokenKey);
    await pref.remove(_dashboardActorTypeKey);
  }
}
