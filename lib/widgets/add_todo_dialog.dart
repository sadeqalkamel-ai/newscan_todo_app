import 'package:flutter/material.dart';
import '../models/todo.dart';

class AddTodoDialog extends StatefulWidget {
  final Todo? todoToEdit;
  final Function(Todo) onSave;

  const AddTodoDialog({super.key, this.todoToEdit, required this.onSave});

  @override
  State<AddTodoDialog> createState() => _AddTodoDialogState();
}

class _AddTodoDialogState extends State<AddTodoDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  Priority _selectedPriority = Priority.medium;
  DateTime? _selectedDeadline;
  TimeOfDay? _selectedTime;
  DateTime? _selectedReminder;
  bool _enableReminder = false;

  Color _getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  Color _getHintColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? const Color.fromARGB(179, 206, 96, 96)
        : Colors.black54;
  }

  @override
  void initState() {
    super.initState();
    if (widget.todoToEdit != null) {
      _titleController.text = widget.todoToEdit!.title;
      _descriptionController.text = widget.todoToEdit!.description;
      _selectedPriority = widget.todoToEdit!.priority;
      _selectedDeadline = widget.todoToEdit!.deadline;
      _selectedReminder = widget.todoToEdit!.reminderTime;
      _enableReminder = widget.todoToEdit!.hasReminder;

      if (_selectedDeadline != null) {
        _selectedTime = TimeOfDay(
          hour: _selectedDeadline!.hour,
          minute: _selectedDeadline!.minute,
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(
    BuildContext context, {
    bool isReminder = false,
  }) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: isReminder
          ? (_selectedReminder ?? DateTime.now().add(const Duration(hours: 1)))
          : (_selectedDeadline ?? DateTime.now().add(const Duration(days: 1))),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null) {
      setState(() {
        if (isReminder) {
          _selectedReminder = pickedDate;
        } else {
          _selectedDeadline = pickedDate;
          _selectedTime ??= const TimeOfDay(hour: 23, minute: 59);
        }
      });
    }
  }

  Future<void> _selectTime(
    BuildContext context, {
    bool isReminder = false,
  }) async {
    final TimeOfDay? pickedTime;

    if (isReminder) {
      pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
    } else {
      if (_selectedDeadline == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('الرجاء اختيار التاريخ أولاً'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      pickedTime = await showTimePicker(
        context: context,
        initialTime: _selectedTime ?? const TimeOfDay(hour: 23, minute: 59),
      );
    }

    if (pickedTime != null) {
      final picked = pickedTime;
      setState(() {
        if (isReminder) {
          final now = DateTime.now();
          _selectedReminder = DateTime(
            now.year,
            now.month,
            now.day,
            picked.hour,
            picked.minute,
          );

          if (_selectedReminder!.isBefore(now)) {
            _selectedReminder = _selectedReminder!.add(const Duration(days: 1));
          }
        } else {
          _selectedTime = picked;
        }
      });
    }
  }

  void _setAutoReminder() {
    if (_selectedDeadline != null) {
      setState(() {
        _enableReminder = true;
        _selectedReminder = _selectedDeadline!.subtract(
          const Duration(hours: 1),
        );
      });
    }
  }

  void _saveTodo() {
    if (_formKey.currentState!.validate()) {
      DateTime? finalDeadline;
      DateTime? finalReminder;

      if (_selectedDeadline != null && _selectedTime != null) {
        finalDeadline = DateTime(
          _selectedDeadline!.year,
          _selectedDeadline!.month,
          _selectedDeadline!.day,
          _selectedTime!.hour,
          _selectedTime!.minute,
        );
      } else if (_selectedDeadline != null) {
        finalDeadline = DateTime(
          _selectedDeadline!.year,
          _selectedDeadline!.month,
          _selectedDeadline!.day,
          23,
          59,
        );
      }

      if (_enableReminder && _selectedReminder != null) {
        finalReminder = _selectedReminder;
      }

      final todo = Todo(
        id:
            widget.todoToEdit?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        createdAt: widget.todoToEdit?.createdAt ?? DateTime.now(),
        deadline: finalDeadline,
        reminderTime: finalReminder,
        priority: _selectedPriority,
        isCompleted: widget.todoToEdit?.isCompleted ?? false,
      );

      widget.onSave(todo);
      Navigator.pop(context);
    }
  }

  void _clearDeadline() {
    setState(() {
      _selectedDeadline = null;
      _selectedTime = null;
    });
  }

  void _clearReminder() {
    setState(() {
      _selectedReminder = null;
      _enableReminder = false;
    });
  }

  String _formatDeadline(BuildContext context) {
    if (_selectedDeadline == null) return 'لا يوجد';

    final date = _selectedDeadline!;
    final time = _selectedTime?.format(context) ?? '23:59';

    return '${date.day}/${date.month}/${date.year} - $time';
  }

  String _formatReminder(BuildContext context) {
    if (_selectedReminder == null) return 'غير محدد';

    final date = _selectedReminder!;
    final time = TimeOfDay(
      hour: date.hour,
      minute: date.minute,
    ).format(context);

    return '${date.day}/${date.month}/${date.year} - $time';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).dialogBackgroundColor,
      title: Text(
        widget.todoToEdit == null ? 'إضافة مهمة جديدة' : 'تعديل المهمة',
        textAlign: TextAlign.right,
        style: TextStyle(
          color: _getTextColor(context),
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                textAlign: TextAlign.right,
                style: TextStyle(color: _getTextColor(context)),
                decoration: InputDecoration(
                  labelText: 'عنوان المهمة *',
                  labelStyle: TextStyle(color: _getHintColor(context)),
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title, color: _getHintColor(context)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: _getHintColor(context).withOpacity(0.5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال عنوان للمهمة';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                textAlign: TextAlign.right,
                style: TextStyle(color: _getTextColor(context)),
                decoration: InputDecoration(
                  labelText: 'وصف المهمة (اختياري)',
                  labelStyle: TextStyle(color: _getHintColor(context)),
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(
                    Icons.description,
                    color: _getHintColor(context),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: _getHintColor(context).withOpacity(0.5),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 16),

              Card(
                color: Theme.of(context).cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: _getHintColor(context).withOpacity(0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'الوقت المحدد',
                            style: TextStyle(
                              color: _getTextColor(context),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_selectedDeadline != null)
                            IconButton(
                              icon: Icon(
                                Icons.clear,
                                size: 18,
                                color: _getHintColor(context),
                              ),
                              onPressed: _clearDeadline,
                              tooltip: 'حذف الوقت المحدد',
                            ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: Icon(
                                Icons.calendar_today,
                                color: Theme.of(context).primaryColor,
                              ),
                              label: Text(
                                _selectedDeadline == null
                                    ? 'اختر تاريخ'
                                    : '${_selectedDeadline!.day}/${_selectedDeadline!.month}/${_selectedDeadline!.year}',
                                style: TextStyle(color: _getTextColor(context)),
                              ),
                              onPressed: () => _selectDate(context),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              icon: Icon(
                                Icons.access_time,
                                color: Theme.of(context).primaryColor,
                              ),
                              label: Text(
                                _selectedTime == null
                                    ? 'اختر وقت'
                                    : _selectedTime!.format(context),
                                style: TextStyle(color: _getTextColor(context)),
                              ),
                              onPressed: () => _selectTime(context),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (_selectedDeadline != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDeadline(context),
                                style: TextStyle(
                                  color: Theme.of(context).primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              if (_selectedDeadline != null)
                                TextButton(
                                  onPressed: _setAutoReminder,
                                  child: const Text('تذكير تلقائي'),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                color: Theme.of(context).cardColor,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(
                    color: _getHintColor(context).withOpacity(0.3),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Switch(
                                value: _enableReminder,
                                onChanged: (value) {
                                  setState(() {
                                    _enableReminder = value;
                                    if (value && _selectedReminder == null) {
                                      _selectedReminder = DateTime.now().add(
                                        const Duration(hours: 1),
                                      );
                                    }
                                  });
                                },
                                activeColor: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'التنبيه',
                                style: TextStyle(
                                  color: _getTextColor(context),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          if (_selectedReminder != null)
                            IconButton(
                              icon: Icon(
                                Icons.clear,
                                size: 18,
                                color: _getHintColor(context),
                              ),
                              onPressed: _clearReminder,
                              tooltip: 'حذف التنبيه',
                            ),
                        ],
                      ),

                      if (_enableReminder) ...[
                        const SizedBox(height: 8),

                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: Icon(
                                  Icons.calendar_today,
                                  color: Theme.of(context).primaryColor,
                                ),
                                label: Text(
                                  _selectedReminder == null
                                      ? 'اختر تاريخ'
                                      : '${_selectedReminder!.day}/${_selectedReminder!.month}/${_selectedReminder!.year}',
                                  style: TextStyle(
                                    color: _getTextColor(context),
                                  ),
                                ),
                                onPressed: () =>
                                    _selectDate(context, isReminder: true),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: Icon(
                                  Icons.access_time,
                                  color: Theme.of(context).primaryColor,
                                ),
                                label: Text(
                                  _selectedReminder == null
                                      ? 'اختر وقت'
                                      : TimeOfDay(
                                          hour: _selectedReminder!.hour,
                                          minute: _selectedReminder!.minute,
                                        ).format(context),
                                  style: TextStyle(
                                    color: _getTextColor(context),
                                  ),
                                ),
                                onPressed: () =>
                                    _selectTime(context, isReminder: true),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        if (_selectedReminder != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _formatReminder(context),
                              style: TextStyle(
                                color: Theme.of(context).primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                'الأولوية:',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: _getTextColor(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: Priority.values.map((priority) {
                  return ChoiceChip(
                    label: Text(
                      priority.name,
                      style: TextStyle(
                        color: _selectedPriority == priority
                            ? priority.color
                            : _getTextColor(context),
                      ),
                    ),
                    selected: _selectedPriority == priority,
                    selectedColor: priority.color.withAlpha(51),
                    backgroundColor: Theme.of(context).cardColor,
                    onSelected: (_) {
                      setState(() {
                        _selectedPriority = priority;
                      });
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('إلغاء', style: TextStyle(color: _getTextColor(context))),
        ),
        ElevatedButton(
          onPressed: _saveTodo,
          child: Text(widget.todoToEdit == null ? 'إضافة' : 'حفظ'),
        ),
      ],
    );
  }
}
