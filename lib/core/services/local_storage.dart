import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/auth/domain/repositories/vendor_session_store.dart';

class LocalStorageService implements VendorSessionStore {
  static const String _clientTokenKey = 'client_token';
  static const String _dashboardActorTypeKey = 'vendor_dashboard_actor_type';
  static const String _deviceIdKey = 'device_id';
  static const String _isMember = 'isMember';
  static const String _currentLocal = 'current_local';
  static const String _fcmDeviceTokenKey = 'vendor_fcm_device_token';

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

  @override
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

  @override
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

  @override
  Future<void> storeDashboardSession({
    required String token,
    required String actorType,
  }) async {
    await storeClientToken(token);
    await storeDashboardActorType(actorType);
  }

  Future<void> storeDeviceId(String deviceId) async {
    try {
      await _secureStorage.write(key: _deviceIdKey, value: deviceId);
    } on Exception {
      rethrow;
    }
  }

  Future<String?> getDeviceId() async {
    final secureDeviceId = await _secureStorage.read(key: _deviceIdKey);
    if (secureDeviceId != null && secureDeviceId.isNotEmpty) {
      return secureDeviceId;
    }

    final SharedPreferences pref = await SharedPreferences.getInstance();
    final legacyDeviceId = pref.getString(_deviceIdKey);

    if (legacyDeviceId != null && legacyDeviceId.isNotEmpty) {
      await _secureStorage.write(key: _deviceIdKey, value: legacyDeviceId);
      await pref.remove(_deviceIdKey);
    }

    return legacyDeviceId;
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
    await _secureStorage.delete(key: _deviceIdKey);
    await pref.remove(_deviceIdKey);
    await pref.remove(_isMember);
  }

  @override
  Future<void> deleteDashboardSession() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await _secureStorage.delete(key: _clientTokenKey);
    await _secureStorage.delete(key: _dashboardActorTypeKey);
    await pref.remove(_clientTokenKey);
    await pref.remove(_dashboardActorTypeKey);
  }

  @override
  Future<void> storeFcmDeviceToken(String token) async {
    try {
      await _secureStorage.write(key: _fcmDeviceTokenKey, value: token);
    } on Exception {
      rethrow;
    }
  }

  @override
  Future<String?> storedFcmDeviceTokenOrNull() async {
    final secure = await _secureStorage.read(key: _fcmDeviceTokenKey);
    if (secure != null && secure.isNotEmpty) return secure;
    final SharedPreferences pref = await SharedPreferences.getInstance();
    final legacy = pref.getString(_fcmDeviceTokenKey);
    if (legacy != null && legacy.isNotEmpty) {
      await _secureStorage.write(key: _fcmDeviceTokenKey, value: legacy);
      await pref.remove(_fcmDeviceTokenKey);
      return legacy;
    }
    return null;
  }

  @override
  Future<void> clearFcmDeviceToken() async {
    final SharedPreferences pref = await SharedPreferences.getInstance();
    await _secureStorage.delete(key: _fcmDeviceTokenKey);
    await pref.remove(_fcmDeviceTokenKey);
  }
}
