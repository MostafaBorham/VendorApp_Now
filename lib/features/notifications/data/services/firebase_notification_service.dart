import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:nowdelivery_vendor_app/core/services/crash_reporter.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {}
}

typedef TokenChangedCallback = Future<void> Function(String newToken);

class FirebaseNotificationService {
  FirebaseNotificationService._();

  static final FirebaseNotificationService instance =
      FirebaseNotificationService._();

  bool _initialized = false;
  FirebaseMessaging? _messaging;
  FlutterLocalNotificationsPlugin? _local;
  StreamSubscription<String>? _tokenSubscription;
  final List<TokenChangedCallback> _onTokenRefreshed = [];
  final List<void Function(RemoteMessage)> _onMessageOpened = [];
  final List<void Function(RemoteMessage)> _onForegroundMessage = [];

  bool get isConfigured => _initialized;
  FirebaseMessaging? get messaging => _messaging;
  FlutterLocalNotificationsPlugin? get localNotifications => _local;

  Future<void> initialize({
    FirebaseOptions? options,
    TokenChangedCallback? onTokenRefresh,
    bool requestAlertPermission = true,
    bool requestBadgePermission = true,
    bool requestSoundPermission = true,
  }) async {
    if (_initialized) return;
    try {
      if (!kIsWeb) {
        FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler,
        );
      }
      try {
        if (Firebase.apps.isEmpty) {
          if (options != null) {
            await Firebase.initializeApp(options: options);
          } else {
            await Firebase.initializeApp();
          }
        } else {
          Firebase.app();
        }
        _messaging = FirebaseMessaging.instance;
      } catch (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'FirebaseNotificationService.initializeApp',
        );
        _messaging = null;
      }

      try {
        _local = FlutterLocalNotificationsPlugin();
        const android = AndroidInitializationSettings('@mipmap/ic_launcher');
        const ios = DarwinInitializationSettings();
        const settings = InitializationSettings(android: android, iOS: ios);
        await _local!.initialize(
          settings,
          onDidReceiveNotificationResponse: (_) {},
        );
      } catch (error, stack) {
        CrashReporter.recordError(
          error,
          stack,
          reason: 'FirebaseNotificationService.localNotificationsInit',
        );
        _local = null;
      }

      if (_messaging != null) {
        if (!kIsWeb &&
            (requestAlertPermission ||
                requestBadgePermission ||
                requestSoundPermission)) {
          try {
            await _messaging!.requestPermission(
              alert: requestAlertPermission,
              badge: requestBadgePermission,
              sound: requestSoundPermission,
              provisional: false,
              carPlay: false,
              criticalAlert: false,
              announcement: false,
            );
          } catch (error, stack) {
            CrashReporter.recordError(
              error,
              stack,
              reason: 'FirebaseNotificationService.requestPermission',
            );
          }
        }

        if (onTokenRefresh != null) {
          _onTokenRefreshed.add(onTokenRefresh);
        }
        try {
          _tokenSubscription = FirebaseMessaging.instance.onTokenRefresh.listen(
            (token) async {
              for (final cb in List.of(_onTokenRefreshed)) {
                try {
                  await cb(token);
                } catch (error, stack) {
                  CrashReporter.recordError(
                    error,
                    stack,
                    reason: 'FirebaseNotificationService.onTokenRefresh.cb',
                  );
                }
              }
            },
            onError: (Object error, StackTrace stack) {
              CrashReporter.recordError(
                error,
                stack,
                reason: 'FirebaseNotificationService.onTokenRefresh.stream',
              );
            },
          );
        } catch (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'FirebaseNotificationService.onTokenRefresh.subscribe',
          );
        }

        try {
          FirebaseMessaging.onMessage.listen((RemoteMessage message) {
            for (final cb in List.of(_onForegroundMessage)) {
              try {
                cb(message);
              } catch (_) {}
            }
            _showLocalNotificationIfNeeded(message);
          });
        } catch (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'FirebaseNotificationService.onMessage.listen',
          );
        }

        try {
          FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
            for (final cb in List.of(_onMessageOpened)) {
              try {
                cb(message);
              } catch (_) {}
            }
          });
        } catch (error, stack) {
          CrashReporter.recordError(
            error,
            stack,
            reason: 'FirebaseNotificationService.onMessageOpenedApp.listen',
          );
        }
      }

      _initialized = true;
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'FirebaseNotificationService.initialize',
      );
    }
  }

  void addOnTokenRefreshed(TokenChangedCallback cb) {
    _onTokenRefreshed.add(cb);
  }

  void addOnMessageOpenedApp(void Function(RemoteMessage) cb) {
    _onMessageOpened.add(cb);
  }

  void addOnForegroundMessage(void Function(RemoteMessage) cb) {
    _onForegroundMessage.add(cb);
  }

  Future<String?> getToken() async {
    try {
      if (_messaging == null) return null;
      return await _messaging!.getToken();
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'FirebaseNotificationService.getToken',
      );
      return null;
    }
  }

  Future<void> deleteToken() async {
    try {
      await _messaging?.deleteToken();
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'FirebaseNotificationService.deleteToken',
      );
    }
  }

  Future<void> _showLocalNotificationIfNeeded(RemoteMessage message) async {
    final local = _local;
    if (local == null) return;
    try {
      final notification = message.notification;
      if (notification == null) return;
      const android = AndroidNotificationDetails(
        'vendor_notifications_channel',
        'Vendor Notifications',
        importance: Importance.max,
        priority: Priority.high,
      );
      const ios = DarwinNotificationDetails();
      const details = NotificationDetails(android: android, iOS: ios);
      final id =
          message.sentTime?.millisecondsSinceEpoch.remainder(1 << 31) ??
          DateTime.now().millisecondsSinceEpoch.remainder(1 << 31);
      await local.show(
        id,
        notification.title,
        notification.body,
        details,
        payload: message.data.toString(),
      );
    } catch (error, stack) {
      CrashReporter.recordError(
        error,
        stack,
        reason: 'FirebaseNotificationService.showLocal',
      );
    }
  }

  Future<void> dispose() async {
    await _tokenSubscription?.cancel();
    _tokenSubscription = null;
    _onTokenRefreshed.clear();
    _onMessageOpened.clear();
    _onForegroundMessage.clear();
    _initialized = false;
  }
}
