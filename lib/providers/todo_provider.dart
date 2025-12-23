import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import '../services/notification_service.dart';

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  final NotificationService _notificationService = NotificationService();

  List<Todo> get todos => _todos;
  List<Todo> get completedTodos =>
      _todos.where((todo) => todo.isCompleted).toList();
  List<Todo> get pendingTodos =>
      _todos.where((todo) => !todo.isCompleted).toList();
  List<Todo> get todosWithReminder =>
      _todos.where((todo) => todo.hasReminder && !todo.isCompleted).toList();

  static const String _storageKey = 'todos';

  TodoProvider() {
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_storageKey);

      if (jsonString != null) {
        final List<dynamic> jsonList = json.decode(jsonString);
        _todos = jsonList.map((json) => Todo.fromMap(json)).toList();

        _scheduleLoadedReminders();
        notifyListeners();
      } else {
        _todos = _getSampleTodos();
        notifyListeners();
        await _saveTodos();
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading todos: $e');
      }
      _todos = _getSampleTodos();
      notifyListeners();
    }
  }

  void _scheduleLoadedReminders() {
    for (final todo in _todos) {
      if (todo.hasReminder &&
          todo.isReminderActive &&
          todo.notificationId > 0) {
        _notificationService.scheduleTaskReminder(
          id: todo.notificationId,
          taskTitle: todo.title,
          reminderTime: todo.reminderTime!,
        );
      }
    }
  }

  Future<void> _saveTodos() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _todos.map((todo) => todo.toMap()).toList();
      final jsonString = json.encode(jsonList);
      await prefs.setString(_storageKey, jsonString);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error saving todos: $e');
      }
    }
  }

  int _generateNotificationId() {
    return DateTime.now().millisecondsSinceEpoch % 100000;
  }

  void addTodo(Todo todo) {
    final notificationId = _generateNotificationId();
    final todoWithNotification = todo.copyWith(notificationId: notificationId);

    _todos.insert(0, todoWithNotification);

    if (todoWithNotification.hasReminder &&
        todoWithNotification.isReminderActive) {
      _notificationService.scheduleTaskReminder(
        id: notificationId,
        taskTitle: todoWithNotification.title,
        reminderTime: todoWithNotification.reminderTime!,
      );
    }

    notifyListeners();
    _saveTodos();
  }

  void toggleTodoCompletion(String id) {
    final index = _todos.indexWhere((todo) => todo.id == id);
    if (index != -1) {
      final todo = _todos[index];
      final isNowCompleted = !todo.isCompleted;

      _todos[index] = todo.copyWith(isCompleted: isNowCompleted);

      if (isNowCompleted && todo.notificationId > 0) {
        _notificationService.cancelNotification(todo.notificationId);
      } else if (!isNowCompleted && todo.hasReminder && todo.isReminderActive) {
        _notificationService.scheduleTaskReminder(
          id: todo.notificationId,
          taskTitle: todo.title,
          reminderTime: todo.reminderTime!,
        );
      }

      notifyListeners();
      _saveTodos();
    }
  }

  void updateTodo(Todo updatedTodo) {
    final index = _todos.indexWhere((todo) => todo.id == updatedTodo.id);
    if (index != -1) {
      final oldTodo = _todos[index];

      if (oldTodo.notificationId > 0) {
        _notificationService.cancelNotification(oldTodo.notificationId);
      }

      final notificationId = updatedTodo.notificationId == 0
          ? _generateNotificationId()
          : updatedTodo.notificationId;

      final todoWithNotification = updatedTodo.copyWith(
        notificationId: notificationId,
      );

      _todos[index] = todoWithNotification;

      if (todoWithNotification.hasReminder &&
          todoWithNotification.isReminderActive &&
          !todoWithNotification.isCompleted) {
        _notificationService.scheduleTaskReminder(
          id: notificationId,
          taskTitle: todoWithNotification.title,
          reminderTime: todoWithNotification.reminderTime!,
        );
      }

      notifyListeners();
      _saveTodos();
    }
  }

  void deleteTodo(String id) {
    final todo = _todos.firstWhere((todo) => todo.id == id);

    if (todo.notificationId > 0) {
      _notificationService.cancelNotification(todo.notificationId);
    }

    _todos.removeWhere((todo) => todo.id == id);
    notifyListeners();
    _saveTodos();
  }

  List<Todo> searchTodos(String query) {
    if (query.isEmpty) return _todos;

    return _todos.where((todo) {
      final titleMatch = todo.title.toLowerCase().contains(query.toLowerCase());
      final descMatch = todo.description.toLowerCase().contains(
        query.toLowerCase(),
      );
      return titleMatch || descMatch;
    }).toList();
  }

  void sortTodos({bool byDate = true, bool ascending = true}) {
    _todos.sort((a, b) {
      if (byDate) {
        return ascending
            ? a.createdAt.compareTo(b.createdAt)
            : b.createdAt.compareTo(a.createdAt);
      } else {
        return ascending
            ? a.title.compareTo(b.title)
            : b.title.compareTo(a.title);
      }
    });
    notifyListeners();
    _saveTodos();
  }

  List<Todo> getTodosByPriority(Priority priority) {
    return _todos.where((todo) => todo.priority == priority).toList();
  }

  int get totalCount => _todos.length;
  int get completedCount => completedTodos.length;
  int get pendingCount => pendingTodos.length;

  double get completionPercentage {
    if (_todos.isEmpty) return 0.0;
    return (completedCount / totalCount) * 100;
  }

  void clearAllTodos() {
    for (final todo in _todos.where((t) => t.notificationId > 0)) {
      _notificationService.cancelNotification(todo.notificationId);
    }
    _todos.clear();
    notifyListeners();
    _saveTodos();
  }

  String exportTodos() {
    final jsonList = _todos.map((todo) => todo.toMap()).toList();
    return json.encode(jsonList);
  }

  Future<bool> importTodos(String jsonString) async {
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      _todos = jsonList.map((json) => Todo.fromMap(json)).toList();
      _scheduleLoadedReminders();
      notifyListeners();
      await _saveTodos();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error importing todos: $e');
      }
      return false;
    }
  }

  List<Todo> _getSampleTodos() {
    return [
      Todo(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'مرحباً بك في تطبيق المهام',
        description: 'هذه مهمة تجريبية، يمكنك حذفها أو تعديلها',
        createdAt: DateTime.now(),
        isCompleted: false,
        priority: Priority.medium,
      ),
      Todo(
        id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
        title: 'تعلم Flutter',
        description: 'دراسة دورة Flutter متقدمة',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
        deadline: DateTime.now().add(const Duration(hours: 2)),
        reminderTime: DateTime.now().add(const Duration(hours: 1)),
        isCompleted: true,
        priority: Priority.high,
      ),
      Todo(
        id: (DateTime.now().millisecondsSinceEpoch + 2).toString(),
        title: 'تسوق أسبوعي',
        description: 'شراء احتياجات المنزل',
        createdAt: DateTime.now().subtract(const Duration(hours: 3)),
        deadline: DateTime.now().add(const Duration(days: 2)),
        reminderTime: DateTime.now().add(const Duration(days: 1)),
        isCompleted: false,
        priority: Priority.low,
      ),
      Todo(
        id: (DateTime.now().millisecondsSinceEpoch + 3).toString(),
        title: 'دفع الفواتير',
        description: 'دفع فواتير الماء والكهرباء',
        createdAt: DateTime.now().subtract(const Duration(days: 2)),
        deadline: DateTime.now().subtract(const Duration(days: 1)),
        isCompleted: false,
        priority: Priority.high,
      ),
    ];
  }

  void cancelAllReminders() {
    for (final todo in _todos.where((t) => t.notificationId > 0)) {
      _notificationService.cancelNotification(todo.notificationId);
    }
  }

  void rescheduleAllReminders() {
    for (final todo in _todos) {
      if (todo.hasReminder && todo.isReminderActive && !todo.isCompleted) {
        _notificationService.scheduleTaskReminder(
          id: todo.notificationId,
          taskTitle: todo.title,
          reminderTime: todo.reminderTime!,
        );
      }
    }
  }
}
