import 'package:flutter/material.dart';
import '../models/todo.dart';

class TodoItem extends StatelessWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final VoidCallback? onReminderToggle;

  const TodoItem({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onEdit,
    this.onReminderToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      elevation: 2,
      color: todo.isCompleted ? Colors.grey[100] : Theme.of(context).cardColor,
      child: ListTile(
        leading: Checkbox(
          value: todo.isCompleted,
          onChanged: (_) => onToggle(),
          activeColor: Theme.of(context).primaryColor,
        ),
        title: Text(
          todo.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            decoration: todo.isCompleted
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: todo.isCompleted
                ? Colors.grey[600]
                : Theme.of(context).textTheme.bodyLarge!.color,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (todo.description.isNotEmpty)
              Text(
                todo.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  color: todo.isCompleted
                      ? Colors.grey[500]
                      : Theme.of(context).textTheme.bodyMedium!.color,
                ),
              ),

            const SizedBox(height: 4),

            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: todo.priority.color.withAlpha(30),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    todo.priority.name,
                    style: TextStyle(
                      fontSize: 11,
                      color: todo.priority.color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                if (todo.deadline != null)
                  Row(
                    children: [
                      Icon(
                        todo.deadlineStatus.icon,
                        size: 14,
                        color: todo.deadlineStatus.color,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${todo.daysRemaining ?? 0} يوم',
                        style: TextStyle(
                          fontSize: 12,
                          color: todo.deadlineStatus.color,
                        ),
                      ),
                    ],
                  ),

                const Spacer(),

                if (todo.hasReminder)
                  GestureDetector(
                    onTap: onReminderToggle,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: todo.isReminderActive
                            ? Colors.blue.withAlpha(30)
                            : Colors.grey.withAlpha(20),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: todo.isReminderActive
                              ? Colors.blue
                              : Colors.grey,
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.notifications,
                            size: 12,
                            color: todo.isReminderActive
                                ? Colors.blue
                                : Colors.grey,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            todo.reminderText,
                            style: TextStyle(
                              fontSize: 11,
                              color: todo.isReminderActive
                                  ? Colors.blue
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!todo.isCompleted && onReminderToggle != null)
              IconButton(
                icon: Icon(
                  todo.hasReminder
                      ? Icons.notifications_active
                      : Icons.notifications_none,
                  size: 20,
                  color: todo.hasReminder ? Colors.blue : Colors.grey,
                ),
                onPressed: onReminderToggle,
                tooltip: todo.hasReminder ? 'إلغاء التنبيه' : 'إضافة تنبيه',
              ),

            IconButton(
              icon: const Icon(Icons.edit, size: 20),
              onPressed: onEdit,
              tooltip: 'تعديل',
            ),

            IconButton(
              icon: const Icon(Icons.delete, size: 20, color: Colors.red),
              onPressed: onDelete,
              tooltip: 'حذف',
            ),
          ],
        ),
      ),
    );
  }
}
