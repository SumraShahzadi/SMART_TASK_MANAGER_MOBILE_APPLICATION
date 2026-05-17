import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/task_provider.dart';
import '../providers/note_provider.dart';
import '../providers/theme_provider.dart';
import '../models/task_model.dart';
import '../services/pdf_service.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'notes_screen.dart';
import 'analytics_screen.dart';
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentTab = 0;
  String _selectedFilter = "All";

  // Tab views mapper
  final List<Widget> _tabs = [
    const TaskDashboardView(),
    const NotesScreen(),
    const AnalyticsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = themeProvider.isDark;

    return Scaffold(
      drawer: const AppSessionDrawer(),
      body: _currentTab == 0
          ? TaskDashboardView(selectedFilter: _selectedFilter, onFilterChanged: (f) => setState(() => _selectedFilter = f))
          : _tabs[_currentTab],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.05),
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentTab,
          selectedItemColor: Colors.deepPurple,
          unselectedItemColor: Colors.grey.shade500,
          backgroundColor: isDark ? const Color(0xFF130E22) : Colors.white,
          elevation: 0,
          onTap: (index) => setState(() => _currentTab = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard_rounded),
              label: "Tasks",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.sticky_note_2_outlined),
              activeIcon: Icon(Icons.sticky_note_2_rounded),
              label: "Notes",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.insights_outlined),
              activeIcon: Icon(Icons.insights_rounded),
              label: "Analytics",
            ),
          ],
        ),
      ),
    );
  }
}

// 🔸 TASK DASHBOARD PANEL VIEW
class TaskDashboardView extends StatefulWidget {
  final String selectedFilter;
  final ValueChanged<String>? onFilterChanged;

  const TaskDashboardView({
    super.key,
    this.selectedFilter = "All",
    this.onFilterChanged,
  });

  @override
  State<TaskDashboardView> createState() => _TaskDashboardViewState();
}

class _TaskDashboardViewState extends State<TaskDashboardView> {
  int? _activeUserId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchActiveData();
    });
  }

  void _fetchActiveData() {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    _activeUserId = auth.currentUser?.id;
    if (_activeUserId != null) {
      Provider.of<TaskProvider>(context, listen: false).loadTasks(_activeUserId!);
      Provider.of<NoteProvider>(context, listen: false).loadNotes(_activeUserId!);
    }
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case "High":
        return Colors.redAccent.shade400;
      case "Medium":
        return Colors.orangeAccent.shade400;
      case "Low":
        return Colors.greenAccent.shade700;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final taskProvider = Provider.of<TaskProvider>(context);
    final noteProvider = Provider.of<NoteProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);

    // Apply Filter logic
    final displayedTasks = widget.selectedFilter == "All"
        ? taskProvider.tasks
        : taskProvider.tasks.where((t) => t.category == widget.selectedFilter).toList();

    final completedCount = taskProvider.tasks.where((t) => t.isCompleted == 1).length;
    final totalCount = taskProvider.tasks.length;
    final double completionPercent = totalCount > 0 ? completedCount / totalCount : 0.0;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Dashboard",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
        ),
        actions: [
          // 📄 EXPORT PDF BUTTON (Challenge 3)
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined, color: Colors.deepPurple),
            tooltip: "Export to PDF",
            onPressed: () async {
              if (_activeUserId != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Generating PDF report...")),
                );
                await PdfService.generateAndShareReport(
                  userEmail: authProvider.currentUser?.email ?? "Guest",
                  tasks: taskProvider.tasks,
                  notes: noteProvider.notes,
                );
              }
            },
          ),
          
          // Theme Toggle Icon
          Consumer<ThemeProvider>(
            builder: (context, theme, _) => IconButton(
              icon: Icon(theme.isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
              onPressed: () => theme.toggleTheme(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Add Task"),
        onPressed: () async {
          final refresh = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          if (refresh == true && _activeUserId != null) {
            _fetchActiveData();
          }
        },
      ),
      body: RefreshIndicator(
        onRefresh: () async => _fetchActiveData(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // 🎨 GORGEOUS VISUAL HEADER BLOCK WITH PROGRESS CIRCLE CustomPainter
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF231B45), const Color(0xFF130E2D)]
                        : [Colors.deepPurple.shade50, Colors.deepPurple.shade100],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.2 : 0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    // Text details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Today's Overview",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.deepPurple.shade900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "$completedCount of $totalCount tasks completed.",
                            style: TextStyle(
                              fontSize: 13,
                              color: isDark ? Colors.grey.shade400 : Colors.deepPurple.shade700,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: Colors.deepPurple.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              totalCount == 0
                                  ? "Let's create some goals!"
                                  : completionPercent == 1.0
                                      ? "All goals checked! 🎉"
                                      : "Keep up the work! 🚀",
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.deepPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    const SizedBox(width: 15),

                    // Custom Circular Progress Ring
                    SizedBox(
                      width: 72,
                      height: 72,
                      child: CustomPaint(
                        painter: ProgressRingPainter(
                          percentage: completionPercent,
                          baseColor: isDark ? Colors.white.withOpacity(0.08) : Colors.deepPurple.withOpacity(0.1),
                          progressColor: Colors.deepPurpleAccent,
                        ),
                        child: Center(
                          child: Text(
                            "${(completionPercent * 100).toStringAsFixed(0)}%",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.deepPurple.shade900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Filter Label
              const Text(
                "Task Categories",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Filter Selection Chips row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: ["All", "Work", "Study", "Personal"].map((category) {
                    final selected = widget.selectedFilter == category;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ChoiceChip(
                        label: Text(category),
                        selected: selected,
                        onSelected: (val) {
                          if (val && widget.onFilterChanged != null) {
                            widget.onFilterChanged!(category);
                          }
                        },
                        selectedColor: Colors.deepPurple,
                        textColor: selected ? Colors.white : null,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 20),

              // Tasks Listing Block
              displayedTasks.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40.0),
                        child: Column(
                          children: [
                            Icon(Icons.checklist_rtl_rounded, size: 48, color: Colors.grey.shade500),
                            const SizedBox(height: 12),
                            Text(
                              "No tasks in this category.\nTap + to add some!",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: displayedTasks.length,
                      itemBuilder: (context, index) {
                        final task = displayedTasks[index];
                        final now = DateTime.now();
                        final due = DateTime.tryParse(task.dueDate);

                        bool overdue = false;
                        if (due != null && task.isCompleted == 0) {
                          overdue = due.isBefore(now);
                        }

                        // ⭐ Premium Hero & Glassmorphic Container Card
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withOpacity(0.04) : Colors.black.withOpacity(0.015),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDark ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.04),
                            ),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.deepPurple.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Hero(
                                tag: "task_icon_${task.id}",
                                child: Icon(
                                  task.category == "Work"
                                      ? Icons.work_outline_rounded
                                      : task.category == "Study"
                                          ? Icons.school_outlined
                                          : Icons.person_outline_rounded,
                                  color: Colors.deepPurple,
                                  size: 20,
                                ),
                              ),
                            ),
                            title: Text(
                              task.title,
                              style: TextStyle(
                                color: _getPriorityColor(task.priority),
                                fontWeight: FontWeight.bold,
                                decoration: task.isCompleted == 1 ? TextDecoration.lineThrough : null,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  task.description,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "Due: ${task.dueDate.split("T")[0]}",
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: overdue ? Colors.redAccent : Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Checkbox Toggle Action
                                Checkbox(
                                  value: task.isCompleted == 1,
                                  activeColor: Colors.deepPurple,
                                  onChanged: (val) async {
                                    if (_activeUserId != null) {
                                      await taskProvider.toggleComplete(task, _activeUserId!);
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text(val == true ? "Task Completed! 🎉" : "Marked Pending"),
                                          backgroundColor: Colors.deepPurple,
                                          duration: const Duration(seconds: 1),
                                        ),
                                      );
                                    }
                                  },
                                ),

                                // Edit icon button
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined, color: Colors.blueAccent, size: 20),
                                  onPressed: () async {
                                    final refresh = await Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => EditTaskScreen(task: task)),
                                    );
                                    if (refresh == true && _activeUserId != null) {
                                      _fetchActiveData();
                                    }
                                  },
                                ),

                                // Delete icon button
                                IconButton(
                                  icon: Icon(Icons.delete_outline_rounded, color: Colors.redAccent.shade200, size: 20),
                                  onPressed: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (ctx) => AlertDialog(
                                        title: const Text("Delete Task?"),
                                        content: const Text("Are you sure you want to permanently erase this task?"),
                                        actions: [
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx, false),
                                            child: const Text("Cancel"),
                                          ),
                                          TextButton(
                                            onPressed: () => Navigator.pop(ctx, true),
                                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                                            child: const Text("Delete"),
                                          ),
                                        ],
                                      ),
                                    );

                                    if (confirm == true && _activeUserId != null) {
                                      await taskProvider.deleteTask(task.id!, _activeUserId!);
                                      if (!mounted) return;
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text("Task Deleted"), backgroundColor: Colors.redAccent),
                                      );
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

// 🔸 CUSTOM PROGRESS CIRCULAR PAINTER
class ProgressRingPainter extends CustomPainter {
  final double percentage;
  final Color baseColor;
  final Color progressColor;

  ProgressRingPainter({
    required this.percentage,
    required this.baseColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    final basePaint = Paint()
      ..color = baseColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, basePaint);

    final sweepAngle = 2 * 3.1415926535 * percentage;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.1415926535 / 2, // Start at 12 o'clock top center
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ProgressRingPainter oldDelegate) {
    return oldDelegate.percentage != percentage ||
        oldDelegate.baseColor != baseColor ||
        oldDelegate.progressColor != progressColor;
  }
}

// 🔸 APP SESSION DRAWER
class AppSessionDrawer extends StatelessWidget {
  const AppSessionDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Provider.of<AuthProvider>(context);
    final email = auth.currentUser?.email ?? "Guest User";

    return Drawer(
      backgroundColor: isDark ? const Color(0xFF130E25) : Colors.white,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.deepPurple, Colors.purpleAccent],
              ),
              color: Colors.deepPurple.shade900,
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.2),
              child: const Icon(Icons.person, color: Colors.white, size: 36),
            ),
            accountName: const Text(
              "Smart Member",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(email),
          ),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.redAccent),
            title: const Text("Log Out", style: TextStyle(color: Colors.redAccent)),
            onTap: () async {
              // Confirm logout dialog
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text("Sign Out?"),
                  content: const Text("Do you wish to logout from this session?"),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Cancel")),
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text("Sign Out"),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await auth.logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Smart Task Manager v1.0.0",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
            ),
          )
        ],
      ),
    );
  }
}