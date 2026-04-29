import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/network/api_endpoints.dart';
import '../../auth/services/auth_service.dart';
import '../models/task_model.dart';

class TaskService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Future<List<TaskModel>> getTasks() async {
    final response = await http.get(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.tasks}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> data = body['tasks'] ?? [];
      return data.map<TaskModel>((task) => TaskModel.fromJson(task)).toList();
    } else {
      throw Exception('Failed to load tasks');
    }
  }

  Future<TaskModel> createTask(Map<String, dynamic> taskData) async {
    final response = await http.post(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.tasks}'),
      headers: await _getHeaders(),
      body: jsonEncode(taskData),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return TaskModel.fromJson(data['task'] ?? data);
    } else {
      throw Exception('Failed to create task');
    }
  }

  Future<TaskModel> updateTask(String id, Map<String, dynamic> taskData) async {
    final response = await http.put(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.taskById(id)}'),
      headers: await _getHeaders(),
      body: jsonEncode(taskData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return TaskModel.fromJson(data['task'] ?? data);
    } else {
      throw Exception('Failed to update task');
    }
  }

  Future<void> deleteTask(String id) async {
    final response = await http.delete(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.taskById(id)}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete task');
    }
  }

  Future<void> completeTask(String id) async {
    final response = await http.patch(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.completeTask(id)}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to complete task');
    }
  }

  Future<void> toggleFavorite(String id) async {
    final response = await http.put(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.favoriteTask(id)}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to toggle favorite');
    }
  }

  Future<List<TaskModel>> getFavorites() async {
    final response = await http.get(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.favorites}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> data = body['favorites'] ?? body['tasks'] ?? [];
      return data.map<TaskModel>((task) => TaskModel.fromJson(task)).toList();
    } else {
      throw Exception('Failed to load favorites');
    }
  }
}
