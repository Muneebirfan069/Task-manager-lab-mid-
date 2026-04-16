

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../database/db_helper.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Task> _todayTasks = [];
  List<Task> _completedTasks = [];
  List<Task> _repeatedTasks = [];

  // Purple/Indigo Theme Colors
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color deepIndigo = const Color(0xFF4F46E5);
  final Color lightIndigo = const Color(0xFFA5B4FC);

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadTasks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadTasks() async {
    final today = await DBHelper.instance.getTodayTasks();
    final completed = await DBHelper.instance.getCompletedTasks();
    final repeated = await DBHelper.instance.getRepeatedTasks();
    setState(() {
      _todayTasks = today;
      _completedTasks = completed;
      _repeatedTasks = repeated;
    });
  }

  Future<void> _deleteTask(int id) async {
    await DBHelper.instance.deleteTask(id);
    _loadTasks();
  }

  Future<void> _toggleComplete(Task task) async {
    await DBHelper.instance.markTaskCompleted(
      task.id!,
      !task.isCompleted,
    );
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F0D24) : const Color(0xFFF5F3FF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [deepIndigo, primaryColor, accentColor],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        foregroundColor: Colors.white,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.task_alt, size: 22),
            ),
            const SizedBox(width: 10),
            const Text(
              'Task Manager',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          // Dark/Light mode toggle
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: Icon(
                themeProvider.isDarkMode
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
              ),
              onPressed: () => themeProvider.toggleTheme(),
              tooltip: 'Toggle Theme',
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.label,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          tabs: [
            Tab(
              icon: const Icon(Icons.today_rounded),
              text: 'Today (${_todayTasks.length})',
            ),
            Tab(
              icon: const Icon(Icons.check_circle_rounded),
              text: 'Done (${_completedTasks.length})',
            ),
            Tab(
              icon: const Icon(Icons.repeat_rounded),
              text: 'Repeat (${_repeatedTasks.length})',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Today Tasks Tab
          _buildTaskList(_todayTasks, showComplete: true),
          // Completed Tasks Tab
          _buildTaskList(_completedTasks, showComplete: false),
          // Repeated Tasks Tab
          _buildTaskList(_repeatedTasks, showComplete: true),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [deepIndigo, primaryColor, accentColor],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton.extended(
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.white,
          elevation: 0,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddTaskScreen(),
              ),
            );
            _loadTasks();
          },
          icon: const Icon(Icons.add_rounded),
          label: const Text(
            'Add Task',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildTaskList(List<Task> tasks, {required bool showComplete}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.task_alt_rounded,
                size: 70,
                color: accentColor.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No tasks available.',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add a new task.',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white38 : Colors.black38,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: accentColor.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.touch_app, color: accentColor, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    'Pull down to refresh',
                    style: TextStyle(color: accentColor, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: accentColor,
      backgroundColor: isDark ? const Color(0xFF1E1B4B) : Colors.white,
      onRefresh: _loadTasks,
      child: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return TaskTile(
            task: task,
            onDelete: () => _deleteTask(task.id!),
            onToggleComplete: () => _toggleComplete(task),
            onEdit: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTaskScreen(task: task),
                ),
              );
              _loadTasks();
            },
            onTap: () async {
              await Navigator.pushNamed(
                context,
                '/detail',
                arguments: task,
              );
              _loadTasks();
            },
          );
        },
      ),
    );
  }
}


