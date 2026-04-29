import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  // ── Colors ──────────────────────────────────────────
  static const _bgColor = Color(0xFF0D0D1A);
  static const _sheetColor = Color(0xFF12122A);
  static const _fieldColor = Color(0xFF1A1A3A);
  static const _plusColor = Color(0xFF4B7BF5);

  // ── Controllers ─────────────────────────────────────
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  // ── State ────────────────────────────────────────────
  String _priority = 'High';
  DateTime? _dueDate;

  List<Map<String, dynamic>> _tasks = [];

  // ── Priority Color ───────────────────────────────────
  Color _priorityColor(String p) {
    switch (p) {
      case 'High':
        return Colors.redAccent;
      case 'Medium':
        return Colors.orangeAccent;
      case 'Low':
        return Colors.greenAccent;
      default:
        return Colors.grey;
    }
  }

  // ── Bottom Sheet ─────────────────────────────────────
  void _showTaskSheet({Map<String, dynamic>? task, int? index}) {
    if (task != null) {
      _titleCtrl.text = task['title'];
      _descCtrl.text = task['desc'] ?? '';
      _priority = task['priority'];
      _dueDate = task['dueDate'];
    } else {
      _titleCtrl.clear();
      _descCtrl.clear();
      _priority = 'High';
      _dueDate = null;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => Container(
          decoration: const BoxDecoration(
            color: _sheetColor,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(28),
            ),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
            left: 24,
            right: 24,
            top: 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // ── Drag Handle ──────────────────────
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[700],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // ── Title ────────────────────────────
                Text(
                  task != null ? 'Edit Task' : 'New Task',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),

                // ── Task Title ───────────────────────
                _label('TASK TITLE *'),
                const SizedBox(height: 8),
                _field(_titleCtrl, 'Mobile App Assignment'),
                const SizedBox(height: 18),

                // ── Description ──────────────────────
                _label('DESCRIPTION'),
                const SizedBox(height: 8),
                _field(
                  _descCtrl,
                  'Optional description...',
                  maxLines: 3,
                ),
                const SizedBox(height: 18),

                // ── Due Date ─────────────────────────
                _label('DUE DATE *'),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                      builder: (ctx, child) => Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Color(0xFF4B7BF5),
                          ),
                        ),
                        child: child!,
                      ),
                    );
                    if (picked != null) {
                      setSheet(() => _dueDate = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: _fieldColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.calendar_month,
                          color: Colors.blueAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _dueDate != null
                              ? DateFormat('MMM dd, yyyy').format(_dueDate!)
                              : 'Select Due Date',
                          style: TextStyle(
                            color: _dueDate != null
                                ? Colors.white
                                : Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                // ── Priority ─────────────────────────
                _label('PRIORITY *'),
                const SizedBox(height: 8),
                Row(
                  children: ['High', 'Medium', 'Low'].map((p) {
                    final selected = _priority == p;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: GestureDetector(
                        onTap: () => setSheet(() => _priority = p),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? _priorityColor(p).withOpacity(0.2)
                                : _fieldColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: selected
                                  ? _priorityColor(p)
                                  : Colors.grey[800]!,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            p,
                            style: TextStyle(
                              color: selected
                                  ? _priorityColor(p)
                                  : Colors.grey,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 28),

                // ── Save Button ──────────────────────
                Center(
                  child: GestureDetector(
                    onTap: () {
                      // Validation
                      if (_titleCtrl.text.trim().isEmpty) {
                        _showError('Task title is required!');
                        return;
                      }
                      if (_dueDate == null) {
                        _showError('Due date is required!');
                        return;
                      }

                      final newTask = {
                        'title': _titleCtrl.text.trim(),
                        'desc': _descCtrl.text.trim(),
                        'dueDate': _dueDate,
                        'priority': _priority,
                        'completed': false,
                      };

                      setState(() {
                        if (index != null) {
                          _tasks[index] = newTask;
                        } else {
                          _tasks.add(newTask);
                        }
                      });

                      Navigator.pop(context);
                    },
                    child: Text(
                      'Save Task',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // ── Bottom Label ─────────────────────
                const Center(
                  child: Text(
                    'ADD / EDIT TASK',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 11,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Helpers ───────────────────────────────────────────
  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
    text,
    style: const TextStyle(
      color: Colors.grey,
      fontSize: 11,
      letterSpacing: 1.5,
      fontWeight: FontWeight.w600,
    ),
  );

  Widget _field(
      TextEditingController ctrl,
      String hint, {
        int maxLines = 1,
      }) =>
      TextField(
        controller: ctrl,
        maxLines: maxLines,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.grey),
          filled: true,
          fillColor: _fieldColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
        ),
      );

  // ── Build ─────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // ── Header ──────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 20,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Greeting
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning,',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 2),
                      Row(
                        children: [
                          Text(
                            'Ahmed ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text('👋', style: TextStyle(fontSize: 20)),
                        ],
                      ),
                    ],
                  ),

                  // Add Button
                  GestureDetector(
                    onTap: () => _showTaskSheet(),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: _plusColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: _plusColor.withOpacity(0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Task List ────────────────────────────
            Expanded(
              child: _tasks.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.checklist_rounded,
                      size: 64,
                      color: Colors.grey[800],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No tasks yet!\nTap + to add one.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _tasks.length,
                itemBuilder: (context, i) {
                  final task = _tasks[i];
                  final completed = task['completed'] as bool;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF12122A),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: completed
                            ? Colors.greenAccent.withOpacity(0.3)
                            : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      children: [
                        // Complete Toggle
                        GestureDetector(
                          onTap: () => setState(
                                () => _tasks[i]['completed'] = !completed,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: completed
                                  ? Colors.greenAccent
                                  : Colors.transparent,
                              border: Border.all(
                                color: completed
                                    ? Colors.greenAccent
                                    : Colors.grey,
                                width: 2,
                              ),
                            ),
                            child: completed
                                ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.black,
                            )
                                : null,
                          ),
                        ),
                        const SizedBox(width: 14),

                        // Task Info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                task['title'],
                                style: TextStyle(
                                  color: completed
                                      ? Colors.grey
                                      : Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  decoration: completed
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                              if ((task['desc'] as String).isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    task['desc'],
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 12,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    DateFormat('MMM dd, yyyy')
                                        .format(task['dueDate']),
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  // Priority Badge
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _priorityColor(
                                        task['priority'],
                                      ).withOpacity(0.15),
                                      borderRadius:
                                      BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      task['priority'],
                                      style: TextStyle(
                                        color: _priorityColor(
                                          task['priority'],
                                        ),
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Edit & Delete Icons
                        Column(
                          children: [
                            GestureDetector(
                              onTap: () => _showTaskSheet(
                                task: task,
                                index: i,
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: Colors.blueAccent,
                                size: 20,
                              ),
                            ),
                            const SizedBox(height: 10),
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _tasks.removeAt(i)),
                              child: const Icon(
                                Icons.delete_outline,
                                color: Colors.redAccent,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}