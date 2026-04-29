import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';

class DeadlineScreen extends StatefulWidget {
  const DeadlineScreen({super.key});

  @override
  State<DeadlineScreen> createState() => _DeadlineScreenState();
}

class _DeadlineScreenState extends State<DeadlineScreen> {
  static const _bgColor    = Color(0xFF0D0D1A);
  static const _cardColor  = Color(0xFF12122A);
  static const _accentBlue = Color(0xFF4B7BF5);

  TaskModel? _selectedTask;

  String _calculateRemaining(String dueDateStr) {
    try {
      final dueDate = DateTime.parse(dueDateStr);
      final now = DateTime.now();
      final difference = dueDate.difference(now);

      if (difference.isNegative) return 'Deadline passed';
      
      if (difference.inDays > 0) {
        return '${difference.inDays} days remaining';
      } else if (difference.inHours > 0) {
        return '${difference.inHours} hours remaining';
      } else {
        return '${difference.inMinutes} minutes remaining';
      }
    } catch (e) {
      return 'Invalid date';
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = context.watch<TaskProvider>().tasks;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Deadline Tracker', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _bgColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Select a task to view deadline', style: TextStyle(color: Colors.grey, fontSize: 14)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(color: _cardColor, borderRadius: BorderRadius.circular(12)),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<TaskModel>(
                  value: _selectedTask,
                  dropdownColor: _cardColor,
                  hint: const Text('Choose Task', style: TextStyle(color: Colors.grey)),
                  isExpanded: true,
                  items: tasks.map((task) => DropdownMenuItem(value: task, child: Text(task.title, style: const TextStyle(color: Colors.white)))).toList(),
                  onChanged: (v) => setState(() => _selectedTask = v),
                ),
              ),
            ),
            const SizedBox(height: 40),
            if (_selectedTask != null) ...[
              _detailRow('Task Deadline', _selectedTask!.dueDate),
              _detailRow('Today', DateTime.now().toString().split(' ').first),
              const Divider(color: Colors.grey, height: 40),
              Center(
                child: Column(
                  children: [
                    const Text('REMAINING TIME', style: TextStyle(color: Colors.grey, fontSize: 12, letterSpacing: 2)),
                    const SizedBox(height: 12),
                    Text(
                      _calculateRemaining(_selectedTask!.dueDate),
                      style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ] else 
              const Center(child: Text('No task selected', style: TextStyle(color: Colors.grey))),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
