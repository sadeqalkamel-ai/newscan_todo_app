import 'package:flutter/material.dart';

class Todo {
  final String id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime? deadline; // موعد التسليم
  final DateTime? reminderTime; // وقت التنبيه
  final bool isCompleted;
  final Priority priority;
  final int notificationId; // معرف الإشعار

  Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    this.deadline,
    this.reminderTime,
    this.isCompleted = false,
    this.priority = Priority.medium,
    this.notificationId = 0, // معرف الإشعار
  });

  Todo copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? deadline,
    DateTime? reminderTime,
    bool? isCompleted,
    Priority? priority,
    int? notificationId,
  }) {
    return Todo(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      deadline: deadline ?? this.deadline,
      reminderTime: reminderTime ?? this.reminderTime,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      notificationId: notificationId ?? this.notificationId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
      'reminderTime': reminderTime?.toIso8601String(),
      'isCompleted': isCompleted,
      'priority': priority.index,
      'notificationId': notificationId,
    };
  }

  factory Todo.fromMap(Map<String, dynamic> map) {
    return Todo(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      createdAt: DateTime.parse(map['createdAt']),
      deadline: map['deadline'] != null
          ? DateTime.parse(map['deadline'])
          : null,
      reminderTime: map['reminderTime'] != null
          ? DateTime.parse(map['reminderTime'])
          : null,
      isCompleted: map['isCompleted'],
      priority: Priority.values[map['priority']],
      notificationId: map['notificationId'] ?? 0,
    );
  }

  // دالة لمعرفة حالة الوقت المحدد
  DeadlineStatus get deadlineStatus {
    if (deadline == null || isCompleted) return DeadlineStatus.none;

    final now = DateTime.now();
    final difference = deadline!.difference(now);

    if (difference.isNegative) {
      return DeadlineStatus.overdue;
    } else if (difference.inDays == 0) {
      return DeadlineStatus.today;
    } else if (difference.inDays <= 3) {
      return DeadlineStatus.upcoming;
    }

    return DeadlineStatus.future;
  }

  // هل هناك تنبيه؟
  bool get hasReminder => reminderTime != null;

  // هل التنبيه فعال؟ (لم ينفذ بعد)
  bool get isReminderActive =>
      hasReminder && reminderTime!.isAfter(DateTime.now()) && !isCompleted;

  // النص الخاص بالتنبيه
  String get reminderText {
    if (!hasReminder) return 'بدون تنبيه';

    final now = DateTime.now();
    final difference = reminderTime!.difference(now);

    if (difference.isNegative) {
      return 'تم التنبيه';
    } else if (difference.inMinutes < 60) {
      return 'بعد ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'بعد ${difference.inHours} ساعة';
    } else {
      return 'بعد ${difference.inDays} يوم';
    }
  }

  // الأيام المتبقية
  int? get daysRemaining {
    if (deadline == null) return null;

    final now = DateTime.now();
    final difference = deadline!.difference(now);
    return difference.inDays + (difference.isNegative ? 0 : 1);
  }
}

// أولوية المهمة
enum Priority { low, medium, high }

// حالة الوقت المحدد
enum DeadlineStatus {
  none, // لا يوجد وقت محدد
  future, // مستقبل (أكثر من 3 أيام)
  upcoming, // قريب (1-3 أيام)
  today, // اليوم
  overdue, // منتهي
}

// ألوان الأولويات
extension PriorityExtension on Priority {
  Color get color {
    switch (this) {
      case Priority.low:
        return Colors.green;
      case Priority.medium:
        return Colors.orange;
      case Priority.high:
        return Colors.red;
    }
  }

  String get name {
    switch (this) {
      case Priority.low:
        return 'منخفضة';
      case Priority.medium:
        return 'متوسطة';
      case Priority.high:
        return 'عالية';
    }
  }
}

// ألوان حالة الوقت المحدد
extension DeadlineStatusExtension on DeadlineStatus {
  Color get color {
    switch (this) {
      case DeadlineStatus.none:
        return Colors.grey;
      case DeadlineStatus.future:
        return Colors.blue;
      case DeadlineStatus.upcoming:
        return Colors.orange;
      case DeadlineStatus.today:
        return Colors.red;
      case DeadlineStatus.overdue:
        return Colors.red[900]!;
    }
  }

  IconData get icon {
    switch (this) {
      case DeadlineStatus.none:
        return Icons.event_busy;
      case DeadlineStatus.future:
        return Icons.event;
      case DeadlineStatus.upcoming:
        return Icons.event_available;
      case DeadlineStatus.today:
        return Icons.event_note;
      case DeadlineStatus.overdue:
        return Icons.warning;
    }
  }

  String get name {
    switch (this) {
      case DeadlineStatus.none:
        return 'لا يوجد وقت محدد';
      case DeadlineStatus.future:
        return 'مستقبل';
      case DeadlineStatus.upcoming:
        return 'قريب';
      case DeadlineStatus.today:
        return 'اليوم';
      case DeadlineStatus.overdue:
        return 'منتهي';
    }
  }
}
