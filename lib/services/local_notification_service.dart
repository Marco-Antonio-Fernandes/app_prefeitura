import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  static const _channelId = 'paranavai_sem_dor_default';
  static const _channelName = 'Paranavaí Sem Dor';
  static const _channelDescription =
      'Avisos de validação de conta e formulários';

  static const _approvalChannelId = 'paranavai_sem_dor_approval';
  static const _approvalChannelName = 'Conta liberada';
  static const _approvalChannelDescription =
      'Aviso imediato quando sua conta for aprovada';

  Future<void> init({
    void Function(String? payload)? onTap,
    bool requestPermission = true,
  }) async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      ),
      onDidReceiveNotificationResponse: (response) {
        onTap?.call(response.payload);
      },
    );

    if (!kIsWeb) {
      final android =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        ),
      );

      await android?.createNotificationChannel(
        const AndroidNotificationChannel(
          _approvalChannelId,
          _approvalChannelName,
          description: _approvalChannelDescription,
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        ),
      );

      if (requestPermission) {
        await android?.requestNotificationsPermission();
      }
    }

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    if (kIsWeb) return false;

    final android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    if (granted != null) return granted;

    final ios =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    final iosGranted = await ios?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    return iosGranted ?? false;
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
    String? payload,
    bool isApproval = false,
  }) async {
    if (kIsWeb) return;
    if (!_initialized) await init(requestPermission: false);

    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        isApproval ? _approvalChannelId : _channelId,
        isApproval ? _approvalChannelName : _channelName,
        channelDescription:
            isApproval ? _approvalChannelDescription : _channelDescription,
        importance: isApproval ? Importance.max : Importance.high,
        priority: isApproval ? Priority.max : Priority.high,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        category: isApproval
            ? AndroidNotificationCategory.status
            : AndroidNotificationCategory.reminder,
      ),
      iOS: DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        interruptionLevel:
            isApproval ? InterruptionLevel.timeSensitive : InterruptionLevel.active,
      ),
    );

    await _plugin.show(
      id,
      title,
      body,
      details,
      payload: payload,
    );
  }

  Future<String?> getLaunchPayload() async {
    if (kIsWeb) return null;
    final details = await _plugin.getNotificationAppLaunchDetails();
    if (details?.didNotificationLaunchApp ?? false) {
      return details?.notificationResponse?.payload;
    }
    return null;
  }
}
