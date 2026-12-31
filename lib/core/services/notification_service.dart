import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Wrapper cho `flutter_local_notifications` & `timezone`.
/// Tuân thủ `docs/contracts/third-party-integration.md` và `docs/core-rules/be-rules.md`:
/// - Channel ID: `expiry_reminders_channel`
/// - Just-in-Time permission request (không xin quyền ồ ạt lúc mở app)
/// - Fallback 5 giây nếu thời điểm nhắc đã ở trong quá khứ
/// - Deep-link callback khi người dùng chạm thông báo
class NotificationService {
  static const String channelId = 'expiry_reminders_channel';
  static const String channelName = 'Nhắc nhở hạn sử dụng thực phẩm';
  static const String channelDescription =
      'Thông báo nhắc trước khi thực phẩm trong tủ lạnh sắp hết hạn sử dụng.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> initialize({
    required void Function(String foodItemId) onNotificationTap,
  }) async {
    if (_initialized) return;

    try {
      tz_data.initializeTimeZones();
    } catch (_) {
      // Bỏ qua nếu timezone đã được khởi tạo trước đó.
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            onNotificationTap(payload);
          }
        },
      );

      // Xử lý cold-start khi người dùng mở app từ trạng thái tắt bằng cách chạm thông báo
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      final launchPayload = launchDetails?.notificationResponse?.payload;
      if ((launchDetails?.didNotificationLaunchApp ?? false) &&
          launchPayload != null &&
          launchPayload.isNotEmpty) {
        onNotificationTap(launchPayload);
      }

      _initialized = true;
    } catch (_) {
      // An toàn trên môi trường không hỗ trợ native notifications (ví dụ unit test).
    }
  }

  /// Xin quyền thông báo theo nguyên tắc Just-in-Time (`security-rbac.md`).
  Future<bool> requestPermissionIfNeeded() async {
    if (kIsWeb) return false;
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidImpl != null) {
        return await androidImpl.requestNotificationsPermission() ?? true;
      }

      final iosImpl = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (iosImpl != null) {
        return await iosImpl.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            ) ??
            false;
      }
    } catch (_) {
      return false;
    }
    return true;
  }

  /// Lên lịch thông báo cục bộ theo múi giờ địa phương (`zonedSchedule`).
  /// Nếu `scheduledAt` nằm trong quá khứ -> tự động hẹn sau 5 giây (`be-rules.md`).
  Future<void> scheduleExpiryNotification({
    required int notificationId,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String foodItemId,
  }) async {
    if (!_initialized) return;

    final now = DateTime.now();
    final effectiveTime = scheduledAt.isAfter(now)
        ? scheduledAt
        : now.add(const Duration(seconds: 5));

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
    );

    try {
      final tzScheduled = tz.TZDateTime.from(effectiveTime, tz.local);
      await _plugin.zonedSchedule(
        id: notificationId,
        title: title,
        body: body,
        scheduledDate: tzScheduled,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: foodItemId,
      );
    } catch (_) {
      // Không làm hỏng giao dịch lưu DB nếu hệ điều hành từ chối lịch nhắc.
    }
  }

  Future<void> cancelNotification(int notificationId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: notificationId);
    } catch (_) {
      // Bỏ qua lỗi khi hủy thông báo không tồn tại.
    }
  }
}
