import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/system_alert.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;
  NotificationService._();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;
  
  // Track notifications already shown to avoid spamming
  final Set<String> _notifiedAlertIds = {};

  Future<void> init() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notificationsPlugin.initialize(
      settings: initSettings,
    );
    _initialized = true;
  }

  Future<void> showIoTAlert(SystemAlert alert) async {
    if (!_initialized) await init();
    
    // Simple anti-spam: only show each type of alert once per session, 
    // or we could use time-based expiration in a production app.
    if (_notifiedAlertIds.contains(alert.id)) return;

    const androidDetails = AndroidNotificationDetails(
      'iot_alerts',
      'IoT Sensor Alerts',
      channelDescription: 'Critical alerts from your farm sensors',
      importance: Importance.high,
      priority: Priority.high,
      enableVibration: true,
      playSound: true,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    // Use a hash of the ID for the notification ID
    final notificationId = alert.id.hashCode;

    await _notificationsPlugin.show(
      id: notificationId,
      title: alert.title,
      body: alert.message,
      notificationDetails: notificationDetails,
    );
    
    _notifiedAlertIds.add(alert.id);
  }
  
  void resetAlertHistory() {
    _notifiedAlertIds.clear();
  }
}
