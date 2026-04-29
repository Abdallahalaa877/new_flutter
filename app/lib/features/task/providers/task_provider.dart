import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskProvider with ChangeNotifier {
  final TaskService _taskService = TaskService();
  List<TaskModel> _tasks = [];
  List<TaskModel> _favoriteTasks = [];
  bool _isLoading = false;

  List<TaskModel> get tasks => _tasks;
  List<TaskModel> get favoriteTasks => _favoriteTasks;
  bool get isLoading => _isLoading;

  Future<void> fetchTasks() async {
    _isLoading = true;
    notifyListeners();
    try {
      _tasks = await _taskService.getTasks();
    } catch (e) {
      debugPrint('Error fetching tasks: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchFavorites() async {
    try {
      _favoriteTasks = await _taskService.getFavorites();
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching favorites: $e');
    }
  }

  Future<void> addTask(Map<String, dynamic> taskData) async {
    try {
      final newTask = await _taskService.createTask(taskData);
      _tasks.add(newTask);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding task: $e');
      rethrow;
    }
  }

  Future<void> updateTask(String id, Map<String, dynamic> taskData) async {
    try {
      final updatedTask = await _taskService.updateTask(id, taskData);
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }
      fetchFavorites(); // Refresh favorites in case it was a favorite
    } catch (e) {
      debugPrint('Error updating task: $e');
      rethrow;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _taskService.deleteTask(id);
      _tasks.removeWhere((t) => t.id == id);
      _favoriteTasks.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting task: $e');
      rethrow;
    }
  }

  Future<void> toggleComplete(String id) async {
    try {
      await _taskService.completeTask(id);
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        final currentStatus = _tasks[index].status;
        _tasks[index] = _tasks[index].copyWith(
          status: currentStatus == 'completed' ? 'pending' : 'completed',
        );
        notifyListeners();
      }
      fetchFavorites();
    } catch (e) {
      debugPrint('Error completing task: $e');
      rethrow;
    }
  }

  Future<void> toggleFavorite(String id) async {
    try {
      await _taskService.toggleFavorite(id);
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index] = _tasks[index].copyWith(isFavorite: !_tasks[index].isFavorite);
        if (_tasks[index].isFavorite) {
          _favoriteTasks.add(_tasks[index]);
        } else {
          _favoriteTasks.removeWhere((t) => t.id == id);
        }
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      rethrow;
    }
  }
}
