
import 'package:flutter/material.dart';
import '../database/db_helper.dart';
import '../models/task.dart';
import '../models/subtask.dart';
import '../services/export_service.dart';
import 'add_task_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task;
  List<Subtask> _subtasks = [];
  final _subtaskController = TextEditingController();

  // Purple/Indigo Theme Colors
  final Color primaryColor = const Color(0xFF6366F1);
  final Color accentColor = const Color(0xFF8B5CF6);
  final Color deepIndigo = const Color(0xFF4F46E5);
  final Color lightIndigo = const Color(0xFFA5B4FC);

  @override
  void initState() {
    super.initState();
    _task = widget.task;
    _loadSubtasks();
  }

  @override
  void dispose() {
    _subtaskController.dispose();
    super.dispose();
  }

  Future<void> _loadSubtasks() async {
    final subtasks = await DBHelper.instance.getSubtasks(_task.id!);
    setState(() {
      _subtasks = subtasks;
      _updateProgress();
    });
  }

  void _updateProgress() {
    if (_subtasks.isEmpty) return;
    final completed = _subtasks.where((s) => s.isCompleted).length;
    final progress = ((completed / _subtasks.length) * 100).round();
    _task.progress = progress;
    DBHelper.instance.updateTask(_task);
  }

  Future<void> _addSubtask() async {
    if (_subtaskController.text.trim().isEmpty) return;
    final subtask = Subtask(
      taskId: _task.id!,
      title: _subtaskController.text.trim(),
    );
    await DBHelper.instance.insertSubtask(subtask);
    _subtaskController.clear();
    _loadSubtasks();
  }

  Future<void> _toggleSubtask(Subtask subtask) async {
    await DBHelper.instance.markSubtaskCompleted(
      subtask.id!,
      !subtask.isCompleted,
    );
    _loadSubtasks();
  }

  Future<void> _deleteSubtask(int id) async {
    await DBHelper.instance.deleteSubtask(id);
    _loadSubtasks();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E1B4B) : Colors.white;
    final borderColor = isDark ? Colors.indigo.shade700 : Colors.indigo.shade100;
    final subtitleColor = isDark ? Colors.grey.shade400 : Colors.grey.shade600;
    final bgColor = isDark ? const Color(0xFF0F0D24) : const Color(0xFFF5F3FF);

    final completedSubtasks = _subtasks.where((s) => s.isCompleted).length;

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
        title: const Text(
          'Task Details',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          PopupMenuButton<String>(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.more_vert),
            ),
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            onSelected: (value) async {
              if (value == 'csv') {
                await ExportService.instance.exportToCSV(context, [_task]);
              } else if (value == 'pdf') {
                await ExportService.instance.exportToPDF(context, [_task]);
              } else if (value == 'email') {
                await ExportService.instance.exportViaEmail(context, [_task]);
              } else if (value == 'edit') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddTaskScreen(task: _task),
                  ),
                );
              }
            },
            itemBuilder: (_) => [
              _buildPopupItem('edit', Icons.edit_rounded, 'Edit Task', primaryColor),
              _buildPopupItem('csv', Icons.table_chart_rounded, 'Export CSV', Colors.green),
              _buildPopupItem('pdf', Icons.picture_as_pdf_rounded, 'Export PDF', Colors.red),
              _buildPopupItem('email', Icons.email_rounded, 'Send Email', Colors.orange),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Task info card
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title row
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, accentColor],
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.assignment_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          _task.title,
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: _task.isCompleted
                              ? const LinearGradient(
                            colors: [Color(0xFF10B981), Color(0xFF34D399)],
                          )
                              : LinearGradient(
                            colors: [Colors.orange.shade600, Colors.orange.shade400],
                          ),
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: (_task.isCompleted ? Colors.green : Colors.orange)
                                  .withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _task.isCompleted
                                  ? Icons.check_circle
                                  : Icons.pending,
                              color: Colors.white,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _task.isCompleted ? 'Done' : 'Pending',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  Divider(color: borderColor, height: 1),
                  const SizedBox(height: 16),

                  // Description
                  if (_task.description.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.notes_rounded, size: 18, color: accentColor),
                        const SizedBox(width: 8),
                        Text(
                          'Description',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isDark ? Colors.white70 : Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: accentColor.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: accentColor.withOpacity(0.2)),
                      ),
                      child: Text(
                        _task.description,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.black87,
                          fontSize: 14,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Details
                  _buildDetailRow(Icons.calendar_today_rounded, 'Due Date', _task.dueDate, isDark),
                  if (_task.dueTime.isNotEmpty)
                    _buildDetailRow(Icons.access_time_rounded, 'Due Time', _task.dueTime, isDark),
                  _buildDetailRow(Icons.category_rounded, 'Category', _task.category, isDark),
                  if (_task.isRepeating)
                    _buildDetailRow(
                      Icons.repeat_rounded,
                      'Repeat Days',
                      _task.repeatDays.isEmpty ? 'Daily' : _task.repeatDays,
                      isDark,
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Progress section
          if (_subtasks.isNotEmpty) ...[
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.1),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: accentColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                Icons.pie_chart_rounded,
                                color: accentColor,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Progress',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '$completedSubtasks / ${_subtasks.length}',
                            style: TextStyle(
                              color: accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Stack(
                      children: [
                        Container(
                          height: 12,
                          decoration: BoxDecoration(
                            color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 500),
                          height: 12,
                          width: (MediaQuery.of(context).size.width - 72) *
                              (_subtasks.isEmpty ? 0 : completedSubtasks / _subtasks.length),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: completedSubtasks == _subtasks.length
                                  ? [const Color(0xFF10B981), const Color(0xFF34D399)]
                                  : [primaryColor, accentColor],
                            ),
                            borderRadius: BorderRadius.circular(6),
                            boxShadow: [
                              BoxShadow(
                                color: accentColor.withOpacity(0.4),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${_task.progress}% Complete',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: accentColor,
                          ),
                        ),
                        if (completedSubtasks == _subtasks.length)
                          Row(
                            children: [
                              const Icon(Icons.celebration, color: Colors.amber, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                'All done!',
                                style: TextStyle(
                                  color: Colors.green.shade400,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Subtasks section
          Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: accentColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.checklist_rounded,
                          color: accentColor,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Subtasks',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Add subtask field
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _subtaskController,
                          style: TextStyle(
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Enter a new subtask...',
                            hintStyle: TextStyle(
                              color: isDark ? Colors.white38 : Colors.black38,
                            ),
                            filled: true,
                            fillColor: isDark
                                ? Colors.grey.shade800.withOpacity(0.5)
                                : Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: (_) => _addSubtask(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, accentColor],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: accentColor.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _addSubtask,
                            borderRadius: BorderRadius.circular(12),
                            child: const Padding(
                              padding: EdgeInsets.all(14),
                              child: Icon(Icons.add, color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Subtask list
                  if (_subtasks.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Column(
                          children: [
                            Icon(
                              Icons.playlist_add_rounded,
                              size: 40,
                              color: accentColor.withOpacity(0.4),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'No subtasks yet — add one above.',
                              style: TextStyle(color: subtitleColor),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _subtasks.length,
                      separatorBuilder: (_, __) => Divider(
                        color: borderColor,
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final subtask = _subtasks[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 4),
                          leading: GestureDetector(
                            onTap: () => _toggleSubtask(subtask),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: subtask.isCompleted
                                    ? const LinearGradient(
                                  colors: [Color(0xFF10B981), Color(0xFF34D399)],
                                )
                                    : null,
                                color: subtask.isCompleted ? null : Colors.transparent,
                                border: Border.all(
                                  color: subtask.isCompleted
                                      ? Colors.transparent
                                      : (isDark ? Colors.grey.shade500 : Colors.grey.shade400),
                                  width: 2,
                                ),
                                boxShadow: subtask.isCompleted
                                    ? [
                                  BoxShadow(
                                    color: Colors.green.withOpacity(0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ]
                                    : null,
                              ),
                              child: subtask.isCompleted
                                  ? const Icon(Icons.check,
                                  size: 16, color: Colors.white)
                                  : null,
                            ),
                          ),
                          title: Text(
                            subtask.title,
                            style: TextStyle(
                              decoration: subtask.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: subtask.isCompleted
                                  ? (isDark ? Colors.grey.shade500 : Colors.grey)
                                  : (isDark ? Colors.white : Colors.black87),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: IconButton(
                            icon: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.delete_outline_rounded,
                                color: Colors.red.shade400,
                                size: 18,
                              ),
                            ),
                            onPressed: () => _deleteSubtask(subtask.id!),
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupItem(
      String value, IconData icon, String text, Color color) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Text(text),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(icon, size: 16, color: accentColor),
          ),
          const SizedBox(width: 10),
          Text(
            '$label: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black54,
              fontSize: 13,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}