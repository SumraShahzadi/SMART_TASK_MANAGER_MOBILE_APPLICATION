import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/task_model.dart';
import '../providers/task_provider.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = Provider.of<TaskProvider>(context);
    final tasks = taskProvider.tasks;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // 1. Math calculations
    final total = tasks.length;
    final completed = tasks.where((t) => t.isCompleted == 1).length;
    final pending = total - completed;
    final completionRate = total > 0 ? (completed / total * 100).toStringAsFixed(1) : "0.0";

    // 2. Calculate category metrics
    final workCount = tasks.where((t) => t.category == "Work").length;
    final studyCount = tasks.where((t) => t.category == "Study").length;
    final personalCount = tasks.where((t) => t.category == "Personal").length;

    String mostActiveCategory = "None";
    int maxCount = 0;
    if (workCount > maxCount) {
      mostActiveCategory = "Work";
      maxCount = workCount;
    }
    if (studyCount > maxCount) {
      mostActiveCategory = "Study";
      maxCount = studyCount;
    }
    if (personalCount > maxCount) {
      mostActiveCategory = "Personal";
      maxCount = personalCount;
    }

    // 3. Weekly completion metrics (past 7 days)
    final now = DateTime.now();
    final List<String> weekdayLabels = [];
    final List<BarChartGroupData> barGroups = [];

    for (int i = 0; i < 7; i++) {
      final day = now.subtract(Duration(days: 6 - i));
      final formattedDay = DateFormat('E').format(day); // e.g. Mon, Tue
      weekdayLabels.add(formattedDay);

      final dateStr = DateFormat('yyyy-MM-dd').format(day);
      final completedOnDay = tasks.where((t) {
        if (t.isCompleted == 1 && t.dueDate.isNotEmpty) {
          final dueStr = t.dueDate.split('T')[0];
          return dueStr == dateStr;
        }
        return false;
      }).length;

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: completedOnDay.toDouble(),
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
              ),
              width: 14,
              borderRadius: BorderRadius.circular(4),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: 5,
                color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.03),
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Productivity Stats"),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Performance summary boxes
            Row(
              children: [
                _buildStatMetric(
                  context,
                  "Completion Rate",
                  "$completionRate%",
                  Icons.trending_up_rounded,
                  Colors.green,
                ),
                const SizedBox(width: 12),
                _buildStatMetric(
                  context,
                  "Active Category",
                  mostActiveCategory,
                  Icons.star_outline_rounded,
                  Colors.amber,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Weekly bar chart card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Weekly Completions",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Number of completed tasks due in the past 7 days.",
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (val, meta) {
                                final index = val.toInt();
                                if (index >= 0 && index < weekdayLabels.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      weekdayLabels[index],
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        barGroups: barGroups,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Category division pie chart
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Category Distribution",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 20),
                  total == 0
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 20.0),
                            child: Text("Create tasks to visualize category stats."),
                          ),
                        )
                      : Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: SizedBox(
                                height: 140,
                                child: PieChart(
                                  PieChartData(
                                    sectionsSpace: 4,
                                    centerSpaceRadius: 35,
                                    sections: [
                                      if (workCount > 0)
                                        PieChartSectionData(
                                          value: workCount.toDouble(),
                                          title: "${(workCount / total * 100).toStringAsFixed(0)}%",
                                          color: Colors.deepPurple,
                                          radius: 30,
                                          titleStyle: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      if (studyCount > 0)
                                        PieChartSectionData(
                                          value: studyCount.toDouble(),
                                          title: "${(studyCount / total * 100).toStringAsFixed(0)}%",
                                          color: Colors.blueAccent,
                                          radius: 30,
                                          titleStyle: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      if (personalCount > 0)
                                        PieChartSectionData(
                                          value: personalCount.toDouble(),
                                          title: "${(personalCount / total * 100).toStringAsFixed(0)}%",
                                          color: Colors.teal,
                                          radius: 30,
                                          titleStyle: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 2,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildLegend("Work", Colors.deepPurple, workCount),
                                  const SizedBox(height: 8),
                                  _buildLegend("Study", Colors.blueAccent, studyCount),
                                  const SizedBox(height: 8),
                                  _buildLegend("Personal", Colors.teal, personalCount),
                                ],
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
    );
  }

  Widget _buildStatMetric(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color accent,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.02),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accent, size: 28),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(String label, Color color, int count) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "$label ($count)",
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }
}
