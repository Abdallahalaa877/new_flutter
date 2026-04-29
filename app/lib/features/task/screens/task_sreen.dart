import 'package:app/features/task/screens/favorite_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../models/task_model.dart';
import 'deadline_screen.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  static const _bgColor    = Color(0xFF0D0D1A);
  static const _sheetColor = Color(0xFF12122A);
  static const _fieldColor = Color(0xFF1A1A3A);
  static const _plusColor  = Color(0xFF4B7BF5);
  static const _accentBlue = Color(0xFF4B7BF5);

  final _titleCtrl = TextEditingController();
  final _descCtrl  = TextEditingController();
  String    _priority = 'High';
  DateTime? _dueDate;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchTasks();
    });
  }

  Color _priorityColor(String p) {
    switch (p) {
      case 'High':   return Colors.redAccent;
      case 'Medium': return Colors.orangeAccent;
      case 'Low':    return Colors.greenAccent;
      default:       return Colors.grey;
    }
  }

  void _showTaskSheet({TaskModel? task}) {
    if (task != null) {
      _titleCtrl.text = task.title;
      _descCtrl.text  = task.description ?? '';
      _priority       = task.priority;
      _dueDate        = DateTime.parse(task.dueDate);
    } else {
      _titleCtrl.clear();
      _descCtrl.clear();
      _priority = 'High';
      _dueDate  = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Container(
          decoration: const BoxDecoration(
            color: _sheetColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 24, right: 24, top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[700], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                Text(task != null ? 'Edit Task' : 'New Task', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                _label('TASK TITLE *'),
                const SizedBox(height: 8),
                _field(_titleCtrl, 'e.g. Mobile Assignment'),
                const SizedBox(height: 18),
                _label('DESCRIPTION'),
                const SizedBox(height: 8),
                _field(_descCtrl, 'Optional description...', maxLines: 3),
                const SizedBox(height: 18),
                _label('DUE DATE *'),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _dueDate ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      builder: (ctx, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: _accentBlue)), child: child!),
                    );
                    if (picked != null) setSheet(() => _dueDate = picked);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(color: _fieldColor, borderRadius: BorderRadius.circular(12)),
                    child: Row(children: [const Icon(Icons.calendar_month, color: Colors.blueAccent, size: 20), const SizedBox(width: 10), Text(_dueDate != null ? DateFormat('yyyy-MM-dd').format(_dueDate!) : 'Select Due Date', style: TextStyle(color: _dueDate != null ? Colors.white : Colors.grey, fontSize: 15))]),
                  ),
                ),
                const SizedBox(height: 18),
                _label('PRIORITY *'),
                const SizedBox(height: 8),
                Row(
                  children: ['High', 'Medium', 'Low'].map((p) {
                    final selected = _priority == p;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setSheet(() => _priority = p),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                          decoration: BoxDecoration(color: selected ? _priorityColor(p).withOpacity(0.2) : _fieldColor, borderRadius: BorderRadius.circular(24), border: Border.all(color: selected ? _priorityColor(p) : Colors.grey[800]!, width: 1.5)),
                          child: Text(p, style: TextStyle(color: selected ? _priorityColor(p) : Colors.grey, fontWeight: selected ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (_titleCtrl.text.trim().isEmpty || _dueDate == null) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Title and Date are required!'))); return;
                      }
                      final taskData = {
                        'title': _titleCtrl.text.trim(),
                        'description': _descCtrl.text.trim(),
                        'due_date': DateFormat('yyyy-MM-dd').format(_dueDate!),
                        'priority': _priority,
                      };
                      try {
                        if (task == null) {
                          await context.read<TaskProvider>().addTask(taskData);
                        } else {
                          await context.read<TaskProvider>().updateTask(task.id, taskData);
                        }
                        Navigator.pop(context);
                      } catch (e) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to save task')));
                      }
                    },
                    style: ElevatedButton.styleFrom(backgroundColor: _accentBlue, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)), padding: const EdgeInsets.symmetric(vertical: 15)),
                    child: const Text('Save Task', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(color: Colors.grey, fontSize: 11, letterSpacing: 1.5, fontWeight: FontWeight.w600));
  Widget _field(TextEditingController ctrl, String hint, {int maxLines = 1}) => TextField(controller: ctrl, maxLines: maxLines, style: const TextStyle(color: Colors.white), decoration: InputDecoration(hintText: hint, hintStyle: const TextStyle(color: Colors.grey), filled: true, fillColor: _fieldColor, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14)));

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.tasks;

    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('All Tasks', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  Row(
                    children: [
                      IconButton(icon: const Icon(Icons.timer_outlined, color: Colors.white), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DeadlineScreen()))),
                      GestureDetector(onTap: () => _showTaskSheet(), child: Container(width: 44, height: 44, decoration: BoxDecoration(color: _plusColor, borderRadius: BorderRadius.circular(14)), child: const Icon(Icons.add, color: Colors.white, size: 26))),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: taskProvider.isLoading 
                ? const Center(child: CircularProgressIndicator())
                : tasks.isEmpty
                  ? const Center(child: Text('No tasks yet!', style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: tasks.length,
                      itemBuilder: (context, i) {
                        final task = tasks[i];
                        final isCompleted = task.status == 'completed';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: _sheetColor, borderRadius: BorderRadius.circular(16), border: Border(left: BorderSide(color: _priorityColor(task.priority), width: 4))),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  GestureDetector(
                                    onTap: () => taskProvider.toggleComplete(task.id),
                                    child: Container(width: 24, height: 24, decoration: BoxDecoration(shape: BoxShape.circle, color: isCompleted ? Colors.greenAccent : Colors.transparent, border: Border.all(color: isCompleted ? Colors.greenAccent : Colors.grey, width: 2)), child: isCompleted ? const Icon(Icons.check, size: 14, color: Colors.black) : null),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                      Text(task.title, style: TextStyle(color: isCompleted ? Colors.grey : Colors.white, fontSize: 16, fontWeight: FontWeight.bold, decoration: isCompleted ? TextDecoration.lineThrough : null)),
                                      Text('Due: ${task.dueDate}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                    ]),
                                  ),
                                  IconButton(icon: Icon(task.isFavorite ? Icons.star : Icons.star_border, color: task.isFavorite ? Colors.amber : Colors.grey, size: 22), onPressed: () => taskProvider.toggleFavorite(task.id)),
                                ],
                              ),
                              const Divider(color: _fieldColor),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Priority: ${task.priority}', style: TextStyle(color: _priorityColor(task.priority), fontSize: 11, fontWeight: FontWeight.bold)),
                                  Text('Status: ${task.status.toUpperCase()}', style: TextStyle(color: isCompleted ? Colors.greenAccent : Colors.orangeAccent, fontSize: 11, fontWeight: FontWeight.bold)),
                                  Row(mainAxisSize: MainAxisSize.min, children: [
                                    IconButton(icon: const Icon(Icons.edit, color: Colors.blueAccent, size: 18), onPressed: () => _showTaskSheet(task: task)),
                                    IconButton(icon: const Icon(Icons.delete, color: Colors.redAccent, size: 18), onPressed: () => taskProvider.deleteTask(task.id)),
                                  ]),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            _bottomNav(context),
          ],
        ),
      ),
    );
  }

  Widget _bottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: _sheetColor, border: Border(top: BorderSide(color: Colors.grey.withOpacity(0.1)))),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.menu, color: _accentBlue), Text('Tasks', style: TextStyle(color: _accentBlue, fontSize: 11))]),
          GestureDetector(onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FavoriteScreen())), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.star_outline, color: Colors.grey[600]), Text('Favorites', style: TextStyle(color: Colors.grey[600], fontSize: 11))])),
          GestureDetector(onTap: () =>Navigator.pushReplacementNamed(context, '/profile'), child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.person_outline, color: Colors.grey[600]), Text('Profile', style: TextStyle(color: Colors.grey[600], fontSize: 11))])),
        ],
      ),
    );
  }
}
