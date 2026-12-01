import 'package:get/get.dart';
import 'package:to_list/services/notification_service.dart';

class NotificationController extends GetxController {
  final NotificationService _notificationService = NotificationService.instance;

  // عدد الإشعارات غير المقروءة
  var unreadCount = 0.obs;
  
  // قائمة الإشعارات
  var notifications = <NotificationItem>[].obs;
  
  @override
  void onInit() {
    super.onInit();
    _notificationService.initialize();
    _loadNotifications();
  }

  /// إرسال إشعار فوري وحفظه في قائمة الإشعارات
  Future<void> sendNotification({
    required String title,
    required String message,
    NotificationType type = NotificationType.reminder,
  }) async {
    final newItem = NotificationItem(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      type: type,
      time: DateTime.now(),
      isRead: false,
    );
    addNotification(newItem);

    await _notificationService.showInstantNotification(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title: title,
      body: message,
    );
  }

  /// جدولة تذكير بمهمة
  Future<void> scheduleTaskReminder({
    required int id,
    required String title,
    required String message,
    required DateTime scheduledDate,
  }) async {
    await _notificationService.scheduleTaskReminder(
      id: id,
      title: title,
      body: message,
      scheduledDate: scheduledDate,
    );
  }

  /// إلغاء تذكير
  Future<void> cancelReminder(int id) async {
    await _notificationService.cancelNotification(id);
  }
  
  // تحميل الإشعارات (محاكاة)
  void _loadNotifications() {
    // محاكاة بيانات الإشعارات
    notifications.value = [
      NotificationItem(
        id: '1',
        title: 'مهمة جديدة مضافة',
        message: 'تم إضافة مهمة "مراجعة التقرير الشهري" لقائمة مهامك',
        type: NotificationType.task,
        time: DateTime.now().subtract(const Duration(minutes: 5)),
        isRead: false,
      ),
      NotificationItem(
        id: '2',
        title: 'تذكير: اجتماع مع الفريق',
        message: 'اجتماع مع فريق التطوير خلال 30 دقيقة',
        type: NotificationType.reminder,
        time: DateTime.now().subtract(const Duration(minutes: 15)),
        isRead: false,
      ),
      NotificationItem(
        id: '3',
        title: 'تم إنجاز المهمة',
        message: 'تهانينا! تم إكمال مهمة "تصميم واجهة المستخدم"',
        type: NotificationType.success,
        time: DateTime.now().subtract(const Duration(hours: 1)),
        isRead: true,
      ),
    ];
    
    _updateUnreadCount();
  }
  
  // تحديث عدد الإشعارات غير المقروءة
  void _updateUnreadCount() {
    unreadCount.value = notifications.where((n) => !n.isRead).length;
  }
  
  // تمييز إشعار كمقروء
  void markAsRead(String notificationId) {
    final index = notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      notifications[index].isRead = true;
      notifications.refresh();
      _updateUnreadCount();
    }
  }
  
  // تمييز جميع الإشعارات كمقروءة
  void markAllAsRead() {
    for (var notification in notifications) {
      notification.isRead = true;
    }
    notifications.refresh();
    _updateUnreadCount();
  }
  
  // إضافة إشعار جديد
  void addNotification(NotificationItem notification) {
    notifications.add(notification);
    _updateUnreadCount();
  }
  
  // حذف إشعار
  void removeNotification(String notificationId) {
    notifications.removeWhere((n) => n.id == notificationId);
    _updateUnreadCount();
  }
  
  // الحصول على الإشعارات غير المقروءة
  List<NotificationItem> get unreadNotifications {
    return notifications.where((n) => !n.isRead).toList();
  }
  
  // الحصول على إشعارات اليوم
  List<NotificationItem> get todayNotifications {
    final today = DateTime.now();
    return notifications.where((n) {
      return n.time.day == today.day &&
          n.time.month == today.month &&
          n.time.year == today.year;
    }).toList();
  }
}

// نموذج الإشعار
class NotificationItem {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final DateTime time;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.time,
    this.isRead = false,
  });
}

// أنواع الإشعارات
enum NotificationType { task, reminder, success, warning, update, system }
