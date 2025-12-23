import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../providers/theme_provider.dart'; // ⬅️ أضفنا
import '../widgets/todo_item.dart';
import '../widgets/add_todo_dialog.dart';
import '../models/todo.dart';
import 'settings_screen.dart'; // ⬅️ أضفنا
import 'about_screen.dart';

// فلترة المواعيد
enum DeadlineFilter {
  all,
  overdue,
  today,
  upcoming,
  withDeadline,
  withoutDeadline,
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';
  bool _isSearching = false;
  DeadlineFilter _selectedDeadlineFilter = DeadlineFilter.all;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showAddTodoDialog({Todo? todoToEdit}) {
    showDialog(
      context: context,
      builder: (context) => AddTodoDialog(
        todoToEdit: todoToEdit,
        onSave: (todo) {
          final provider = Provider.of<TodoProvider>(context, listen: false);
          if (todoToEdit == null) {
            provider.addTodo(todo);
          } else {
            provider.updateTodo(todo);
          }
        },
      ),
    );
  }

  void _showReminderDialog(
    BuildContext context,
    Todo todo,
    TodoProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إدارة التنبيه'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.notifications,
                color: todo.hasReminder ? Colors.blue : Colors.grey,
              ),
              title: Text(todo.hasReminder ? 'التنبيه مفعل' : 'لا يوجد تنبيه'),
              subtitle: todo.hasReminder
                  ? Text('ينشط في: ${_formatDateTime(todo.reminderTime!)}')
                  : null,
            ),
            if (todo.hasReminder) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.edit),
                title: const Text('تعديل التنبيه'),
                onTap: () {
                  Navigator.pop(context);
                  _showAddTodoDialog(todoToEdit: todo);
                },
              ),
              ListTile(
                leading: const Icon(Icons.snooze),
                title: const Text('تأجيل التنبيه'),
                onTap: () {
                  final newReminderTime = todo.reminderTime!.add(
                    const Duration(hours: 1),
                  );
                  final updatedTodo = todo.copyWith(
                    reminderTime: newReminderTime,
                  );
                  provider.updateTodo(updatedTodo);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم تأجيل التنبيه لمدة ساعة')),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.notifications_off, color: Colors.red),
                title: const Text('إلغاء التنبيه'),
                onTap: () {
                  final updatedTodo = todo.copyWith(reminderTime: null);
                  provider.updateTodo(updatedTodo);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('تم إلغاء التنبيه')),
                  );
                },
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  // فلترة المهام حسب المواعيد
  List<Todo> _filterTodosByDeadline(List<Todo> todos, DeadlineFilter filter) {
    switch (filter) {
      case DeadlineFilter.all:
        return todos;
      case DeadlineFilter.overdue:
        return todos
            .where((todo) => todo.deadlineStatus == DeadlineStatus.overdue)
            .toList();
      case DeadlineFilter.today:
        return todos
            .where((todo) => todo.deadlineStatus == DeadlineStatus.today)
            .toList();
      case DeadlineFilter.upcoming:
        return todos
            .where((todo) => todo.deadlineStatus == DeadlineStatus.upcoming)
            .toList();
      case DeadlineFilter.withDeadline:
        return todos.where((todo) => todo.deadline != null).toList();
      case DeadlineFilter.withoutDeadline:
        return todos.where((todo) => todo.deadline == null).toList();
    }
  }

  Widget _buildEmptyState([bool isSearch = false]) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isSearch ? Icons.search_off : Icons.task_alt,
            size: 80,
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.3),
          ),
          const SizedBox(height: 20),
          Text(
            isSearch ? 'لا توجد نتائج للبحث' : 'لا توجد مهام حالياً',
            style: TextStyle(
              fontSize: 18,
              color: Theme.of(
                context,
              ).colorScheme.onBackground.withOpacity(0.6),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            isSearch
                ? 'جرب كلمات بحث أخرى'
                : 'انقر على زر (+) لإضافة مهمة جديدة',
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(
                context,
              ).colorScheme.onBackground.withOpacity(0.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTodoList(List<Todo> todos, TodoProvider provider) {
    List<Todo> filteredTodos = _searchQuery.isNotEmpty
        ? provider.searchTodos(_searchQuery)
        : todos;

    filteredTodos = _filterTodosByDeadline(
      filteredTodos,
      _selectedDeadlineFilter,
    );

    if (filteredTodos.isEmpty) {
      return _buildEmptyState(_searchQuery.isNotEmpty);
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: filteredTodos.length,
      itemBuilder: (context, index) {
        final todo = filteredTodos[index];
        return TodoItem(
          todo: todo,
          onToggle: () => provider.toggleTodoCompletion(todo.id),
          onDelete: () => provider.deleteTodo(todo.id),
          onEdit: () => _showAddTodoDialog(todoToEdit: todo),
          onReminderToggle: () {
            _showReminderDialog(context, todo, provider);
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final todoProvider = Provider.of<TodoProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'ابحث في المهام...',
                  border: InputBorder.none,
                  hintStyle: const TextStyle(color: Colors.white70),
                ),
                style: const TextStyle(color: Colors.white),
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
              )
            : const Text('قائمة المهام'),
        centerTitle: true,
        actions: [
          // زر البحث
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: () {
              setState(() {
                _isSearching = !_isSearching;
                if (!_isSearching) {
                  _searchQuery = '';
                }
              });
            },
          ),

          // زر الفلترة
          PopupMenuButton<DeadlineFilter>(
            icon: const Icon(Icons.filter_alt),
            onSelected: (DeadlineFilter filter) {
              setState(() {
                _selectedDeadlineFilter = filter;
              });
            },
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<DeadlineFilter>>[
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.all,
                    child: Text('كل المهام'),
                  ),
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.overdue,
                    child: Row(
                      children: [
                        Icon(Icons.warning, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text('منتهية'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.today,
                    child: Row(
                      children: [
                        Icon(Icons.today, color: Colors.red, size: 20),
                        SizedBox(width: 8),
                        Text('اليوم'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.upcoming,
                    child: Row(
                      children: [
                        Icon(
                          Icons.event_available,
                          color: Colors.orange,
                          size: 20,
                        ),
                        SizedBox(width: 8),
                        Text('قريبة (1-3 أيام)'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.withDeadline,
                    child: Row(
                      children: [
                        Icon(Icons.access_time, color: Colors.blue, size: 20),
                        SizedBox(width: 8),
                        Text('بموعد محدد'),
                      ],
                    ),
                  ),
                  const PopupMenuItem<DeadlineFilter>(
                    value: DeadlineFilter.withoutDeadline,
                    child: Row(
                      children: [
                        Icon(Icons.event_busy, color: Colors.grey, size: 20),
                        SizedBox(width: 8),
                        Text('بدون موعد'),
                      ],
                    ),
                  ),
                ],
          ),

          // زر الإحصائيات
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              Navigator.pushNamed(context, '/stats');
            },
          ),

          // زر تبديل المظهر
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () {
              themeProvider.toggleTheme(!themeProvider.isDarkMode);
            },
          ),

          // زر الإعدادات
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AboutScreen()),
              );
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Theme.of(context).colorScheme.onPrimary,
          labelColor: Theme.of(context).colorScheme.onPrimary,
          unselectedLabelColor: Theme.of(
            context,
          ).colorScheme.onPrimary.withOpacity(0.7),
          tabs: [
            Tab(text: 'الكل (${todoProvider.totalCount})'),
            Tab(text: 'قيد التنفيذ (${todoProvider.pendingCount})'),
            Tab(text: 'منتهية (${todoProvider.completedCount})'),
          ],
        ),
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTodoList(todoProvider.todos, todoProvider),
          _buildTodoList(todoProvider.pendingTodos, todoProvider),
          _buildTodoList(todoProvider.completedTodos, todoProvider),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTodoDialog(),
        icon: const Icon(Icons.add),
        label: const Text('إضافة مهمة'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
    );
  }
}
