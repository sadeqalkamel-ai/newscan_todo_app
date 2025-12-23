import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../providers/theme_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  // دالة للحصول على ألوان النص حسب الثيم
  Color _getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white
        : Colors.black;
  }

  Color _getSubTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? Colors.white70
        : Colors.black54;
  }

  void _showExportDialog(BuildContext context, String data) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: Text(
          'تصدير البيانات',
          style: TextStyle(color: _getTextColor(context)),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'انسخ البيانات التالية لحفظها:',
              style: TextStyle(color: _getTextColor(context)),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: _getSubTextColor(context)),
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(context).cardColor,
              ),
              child: SelectableText(
                data,
                style: TextStyle(
                  fontFamily: 'monospace',
                  color: _getTextColor(context),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إغلاق',
              style: TextStyle(color: _getTextColor(context)),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog(
    BuildContext context,
    TodoProvider provider,
  ) async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: Text(
          'استيراد البيانات',
          style: TextStyle(color: _getTextColor(context)),
        ),
        content: TextField(
          controller: controller,
          maxLines: 5,
          style: TextStyle(color: _getTextColor(context)),
          decoration: InputDecoration(
            labelText: 'الصق البيانات هنا',
            labelStyle: TextStyle(color: _getSubTextColor(context)),
            border: const OutlineInputBorder(),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: _getSubTextColor(context)),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Theme.of(context).primaryColor),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إلغاء',
              style: TextStyle(color: _getTextColor(context)),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.isNotEmpty) {
                final success = await provider.importTodos(controller.text);
                Navigator.pop(context);

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('تم استيراد البيانات بنجاح'),
                      backgroundColor: Colors.green,
                    ),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text('فشل استيراد البيانات'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('استيراد'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmationDialog(
    BuildContext context,
    TodoProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        title: Text(
          'تأكيد الحذف',
          style: TextStyle(color: _getTextColor(context)),
        ),
        content: Text(
          'هل أنت متأكد من حذف جميع المهام؟ لا يمكن التراجع عن هذا الإجراء.',
          style: TextStyle(color: _getTextColor(context)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'إلغاء',
              style: TextStyle(color: _getTextColor(context)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              provider.clearAllTodos();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف جميع المهام'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('حذف الكل'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final todoProvider = Provider.of<TodoProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات'), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // المظهر
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: ListTile(
              leading: Icon(Icons.color_lens, color: _getTextColor(context)),
              title: Text(
                'المظهر',
                style: TextStyle(color: _getTextColor(context)),
              ),
              trailing: Switch(
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme(value);
                },
              ),
            ),
          ),

          const SizedBox(height: 16),

          // معلومات التطبيق
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: ListTile(
              leading: Icon(Icons.info, color: _getTextColor(context)),
              title: Text(
                'عن التطبيق',
                style: TextStyle(color: _getTextColor(context)),
              ),
              subtitle: Text(
                'الإصدار 2.0.0\nتطبيق إدارة المهام المتقدم',
                style: TextStyle(color: _getSubTextColor(context)),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // إحصائيات المهام
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'إحصائيات المهام',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'إجمالي المهام:',
                        style: TextStyle(color: _getTextColor(context)),
                      ),
                      Text(
                        todoProvider.totalCount.toString(),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'مكتملة:',
                        style: TextStyle(color: _getTextColor(context)),
                      ),
                      Text(
                        todoProvider.completedCount.toString(),
                        style: const TextStyle(
                          color: Colors.green,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'قيد التنفيذ:',
                        style: TextStyle(color: _getTextColor(context)),
                      ),
                      Text(
                        todoProvider.pendingCount.toString(),
                        style: const TextStyle(
                          color: Colors.orange,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'نسبة الإنجاز:',
                        style: TextStyle(color: _getTextColor(context)),
                      ),
                      Text(
                        '${todoProvider.completionPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // إدارة البيانات
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.backup, color: _getTextColor(context)),
                  title: Text(
                    'تصدير البيانات',
                    style: TextStyle(color: _getTextColor(context)),
                  ),
                  onTap: () {
                    final data = todoProvider.exportTodos();
                    _showExportDialog(context, data);
                  },
                ),

                const Divider(height: 1),

                ListTile(
                  leading: Icon(Icons.restore, color: _getTextColor(context)),
                  title: Text(
                    'استيراد البيانات',
                    style: TextStyle(color: _getTextColor(context)),
                  ),
                  onTap: () => _showImportDialog(context, todoProvider),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // الإجراءات الخطرة
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.delete_sweep, color: Colors.red),
                  title: Text(
                    'حذف جميع المهام',
                    style: TextStyle(color: Colors.red),
                  ),
                  onTap: () =>
                      _showDeleteConfirmationDialog(context, todoProvider),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'تحذير: هذا الإجراء لا يمكن التراجع عنه',
                    style: TextStyle(
                      color: _getSubTextColor(context),
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // معلومات التقنية
          Card(
            color: Theme.of(context).cardColor,
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'معلومات التقنية',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getTextColor(context),
                    ),
                  ),
                  const SizedBox(height: 8),

                  Text(
                    '• المهام المخزنة: ${todoProvider.todos.length}',
                    style: TextStyle(color: _getSubTextColor(context)),
                  ),
                  Text(
                    '• التخزين المحلي: مفعل',
                    style: TextStyle(color: _getSubTextColor(context)),
                  ),
                  Text(
                    '• دعم اللغة العربية: كامل',
                    style: TextStyle(color: _getSubTextColor(context)),
                  ),
                  Text(
                    '• إدارة المواعيد: متقدمة',
                    style: TextStyle(color: _getSubTextColor(context)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
