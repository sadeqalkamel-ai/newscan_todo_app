import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/todo_provider.dart';
import '../widgets/stats_card.dart';
import '../models/todo.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  // دالة مساعدة للحصول على لون النص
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

  // دالة لبناء صف إحصائي
  Widget _buildStatRow(
    String label,
    int count,
    Color color,
    BuildContext context,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 16, color: _getTextColor(context)),
            ),
          ),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TodoProvider>(context);

    // إحصائيات المواعيد
    int overdueCount = 0;
    int todayCount = 0;
    int upcomingCount = 0;
    int futureCount = 0;
    int withDeadlineCount = 0;
    int withoutDeadlineCount = 0;

    for (final todo in provider.todos) {
      if (todo.deadline == null) {
        withoutDeadlineCount++;
      } else {
        withDeadlineCount++;
        if (!todo.isCompleted) {
          switch (todo.deadlineStatus) {
            case DeadlineStatus.overdue:
              overdueCount++;
              break;
            case DeadlineStatus.today:
              todayCount++;
              break;
            case DeadlineStatus.upcoming:
              upcomingCount++;
              break;
            case DeadlineStatus.future:
              futureCount++;
              break;
            case DeadlineStatus.none:
              break;
          }
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('الإحصائيات'), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // بطاقات الإحصائيات الرئيسية
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                StatsCard(
                  title: 'إجمالي المهام',
                  count: provider.totalCount,
                  icon: Icons.task,
                  color: Theme.of(context).primaryColor,
                ),
                StatsCard(
                  title: 'مكتملة',
                  count: provider.completedCount,
                  icon: Icons.check_circle,
                  color: Colors.green,
                ),
                StatsCard(
                  title: 'قيد التنفيذ',
                  count: provider.pendingCount,
                  icon: Icons.access_time,
                  color: Colors.orange,
                ),
                StatsCard(
                  title: 'النسبة %',
                  count: provider.completionPercentage.toInt(),
                  icon: Icons.percent,
                  color: Colors.purple,
                ),
              ],
            ),

            const SizedBox(height: 32),

            // توزيع المهام حسب الأولوية
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'توزيع المهام حسب الأولوية',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 16),

                    ...Priority.values.map((priority) {
                      final count = provider
                          .getTodosByPriority(priority)
                          .length;
                      final percentage = provider.totalCount > 0
                          ? (count / provider.totalCount * 100).toStringAsFixed(
                              1,
                            )
                          : '0.0';

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: priority.color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${priority.name}:',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: _getTextColor(context),
                                ),
                              ),
                            ),
                            Text(
                              '$count ($percentage%)',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: priority.color,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // إحصائيات المواعيد
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'حالة المواعيد',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 16),

                    _buildStatRow(
                      'منتهي',
                      overdueCount,
                      DeadlineStatus.overdue.color,
                      context,
                    ),
                    _buildStatRow(
                      'اليوم',
                      todayCount,
                      DeadlineStatus.today.color,
                      context,
                    ),
                    _buildStatRow(
                      'قريب (1-3 أيام)',
                      upcomingCount,
                      DeadlineStatus.upcoming.color,
                      context,
                    ),
                    _buildStatRow(
                      'مستقبل (>3 أيام)',
                      futureCount,
                      DeadlineStatus.future.color,
                      context,
                    ),
                    _buildStatRow(
                      'بموعد محدد',
                      withDeadlineCount,
                      Theme.of(context).primaryColor,
                      context,
                    ),
                    _buildStatRow(
                      'بدون موعد',
                      withoutDeadlineCount,
                      Colors.grey,
                      context,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // نسبة الإنجاز
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      'نسبة الإنجاز',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: 150,
                      height: 150,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: provider.completionPercentage / 100,
                            strokeWidth: 15,
                            backgroundColor: _getSubTextColor(
                              context,
                            ).withOpacity(0.2),
                            color: Theme.of(context).primaryColor,
                          ),

                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${provider.completionPercentage.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                              Text(
                                'مكتمل',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _getSubTextColor(context),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // معلومات إضافية
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              color: Theme.of(context).cardColor,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'معلومات إضافية',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: _getTextColor(context),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'متوسط الأولوية:',
                          style: TextStyle(color: _getTextColor(context)),
                        ),
                        Text(
                          _getAveragePriority(provider),
                          style: TextStyle(
                            color: Theme.of(context).primaryColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'أقدم مهمة:',
                          style: TextStyle(color: _getTextColor(context)),
                        ),
                        Text(
                          provider.todos.isNotEmpty
                              ? 'منذ ${_getDaysAgo(provider.todos.last.createdAt)} يوم'
                              : 'لا توجد',
                          style: TextStyle(color: _getSubTextColor(context)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'أحدث مهمة:',
                          style: TextStyle(color: _getTextColor(context)),
                        ),
                        Text(
                          provider.todos.isNotEmpty
                              ? 'منذ ${_getDaysAgo(provider.todos.first.createdAt)} يوم'
                              : 'لا توجد',
                          style: TextStyle(color: _getSubTextColor(context)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getAveragePriority(TodoProvider provider) {
    if (provider.todos.isEmpty) return 'لا توجد';

    int highCount = provider.getTodosByPriority(Priority.high).length;
    int mediumCount = provider.getTodosByPriority(Priority.medium).length;
    int lowCount = provider.getTodosByPriority(Priority.low).length;

    if (highCount > mediumCount && highCount > lowCount) return 'عالية';
    if (mediumCount > highCount && mediumCount > lowCount) return 'متوسطة';
    return 'منخفضة';
  }

  int _getDaysAgo(DateTime date) {
    final difference = DateTime.now().difference(date);
    return difference.inDays;
  }
}
