import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

// Model untuk data NexBox (disederhanakan)
class BoxData {
  final double distance;
  final double fillPercentage;
  final DateTime timestamp;

  BoxData({
    required this.distance,
    required this.fillPercentage,
    required this.timestamp,
  });

  bool get needsAttention => fillPercentage >= 0.7; // >= 70%
  bool get isUrgent => fillPercentage >= 0.80; // >= 80%
  bool get isCritical => fillPercentage >= 0.90; // >= 88%

  String get statusText {
    if (fillPercentage < 0.3) return 'Tersedia';
    if (fillPercentage < 0.7) return 'Sedang';
    if (fillPercentage < 0.9) return 'Hampir Penuh';
    return 'Penuh';
  }
}

class NexBoxNotificationService {
  static final NexBoxNotificationService _instance = NexBoxNotificationService._internal();
  factory NexBoxNotificationService() => _instance;
  NexBoxNotificationService._internal();

  final _notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  DateTime? _lastNotificationTime;

  Future<void> initNotification() async {
    if (_isInitialized) return;

    const androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInitializationSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: iosInitializationSettings,
    );

    await _notificationsPlugin.initialize(initializationSettings);
    await _requestPermissions();
    await _createNotificationChannels();
    _isInitialized = true;
  }

  Future<void> _createNotificationChannels() async {
    const urgentChannel = AndroidNotificationChannel(
      'nexbox_urgent',
      'NexBox Alerts',
      description: 'Notifikasi penting untuk status box',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    );

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(urgentChannel);
  }

  Future<void> _requestPermissions() async {
    await Permission.notification.request();
  }

  // Cegah spam notification dengan cooldown 5 menit
  bool _shouldShowNotification() {
    if (_lastNotificationTime == null) return true;

    final now = DateTime.now();
    final timeDiff = now.difference(_lastNotificationTime!);
    return timeDiff.inMinutes >= 5;
  }

  Future<void> checkAndShowNotification(BoxData boxData) async {
    if (!_isInitialized || !_shouldShowNotification()) return;

    String title;
    String body;
    Int64List? vibrationPattern;

    if (boxData.isCritical) {
      title = '🚨 NEXBOX PENUH!';
      body = 'Box sudah ${(boxData.fillPercentage * 100).toStringAsFixed(0)}% penuh - Segera kosongkan!';
      vibrationPattern = Int64List.fromList([0, 1000, 500, 1000]);
    } else if (boxData.isUrgent) {
      title = '⚠️ NEXBOX HAMPIR PENUH';
      body = 'Box sudah ${(boxData.fillPercentage * 100).toStringAsFixed(0)}% penuh - Perlu perhatian';
      vibrationPattern = Int64List.fromList([0, 500, 250, 500]);
    } else {
      return; // Tidak perlu notifikasi untuk kondisi normal
    }

    final AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'nexbox_urgent',
      'NexBox Alerts',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      vibrationPattern: vibrationPattern,
      color: boxData.isCritical ? const Color(0xFFD32F2F) : const Color(0xFFFF9800),
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 500,
      title,
      body,
      details,
    );

    _lastNotificationTime = DateTime.now();
  }

  // Helper method untuk convert Firebase data ke BoxData
  static BoxData createBoxDataFromFirebase(double distance) {
    const double maxHeight = 25.0; // Sesuaikan dengan kode Anda
    double fillPercentage = (maxHeight - distance) / maxHeight;
    fillPercentage = fillPercentage.clamp(0.0, 1.0);

    return BoxData(
      distance: distance,
      fillPercentage: fillPercentage,
      timestamp: DateTime.now(),
    );
  }
}