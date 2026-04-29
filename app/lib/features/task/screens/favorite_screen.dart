import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  static const _bgColor    = Color(0xFF0D0D1A);
  static const _cardColor  = Color(0xFF12122A);
  static const _accentBlue = Color(0xFF4B7BF5);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().fetchFavorites();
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

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<TaskProvider>().favoriteTasks;

    return Scaffold(
      backgroundColor: _bgColor,
      appBar: AppBar(
        title: const Text('Favorite Tasks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: _bgColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: favorites.isEmpty
          ? const Center(child: Text('No favorite tasks yet!', style: TextStyle(color: Colors.grey)))
          : ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              itemCount: favorites.length,
              itemBuilder: (context, i) {
                final task = favorites[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border(left: BorderSide(color: _priorityColor(task.priority), width: 3)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(task.title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                            Text('Due: ${task.dueDate}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                            Text('Priority: ${task.priority}', style: TextStyle(color: _priorityColor(task.priority), fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.star, color: Colors.amber),
                        onPressed: () => context.read<TaskProvider>().toggleFavorite(task.id),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
