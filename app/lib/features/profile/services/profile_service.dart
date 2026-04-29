import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../core/network/api_endpoints.dart';
import '../../auth/models/user_model.dart';
import '../../auth/services/auth_service.dart';

class ProfileService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _getHeaders() async {
    final token = await _authService.getToken();
    return {
      'Authorization': 'Bearer $token',
    };
  }

  Future<UserModel> getProfile() async {
    final response = await http.get(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.profile}'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final userData = (data is Map && data.containsKey('user')) ? data['user'] : data;
      return UserModel.fromJson(userData);
    } else {
      throw Exception('Failed to load profile');
    }
  }

  Future<UserModel> updateProfile(Map<String, dynamic> profileData) async {
    final headers = await _getHeaders();
    headers['Content-Type'] = 'application/json';

    final response = await http.put(
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.profile}'),
      headers: headers,
      body: jsonEncode(profileData),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final userData = (data is Map && data.containsKey('user')) ? data['user'] : data;
      return UserModel.fromJson(userData);
    } else {
      throw Exception('Failed to update profile');
    }
  }

  Future<UserModel> uploadPhoto(File imageFile) async {
    final token = await _authService.getToken();
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('${ApiEndpoints.baseUrl}${ApiEndpoints.profilePhoto}'),
    );

    request.headers['Authorization'] = 'Bearer $token';
    
    String extension = imageFile.path.split('.').last.toLowerCase();
    
    // Changing field name to 'profile_photo'
    request.files.add(
      await http.MultipartFile.fromPath(
        'profile_photo', 
        imageFile.path,
        contentType: MediaType('image', extension == 'png' ? 'png' : 'jpeg'),
      ),
    );

    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = jsonDecode(response.body);
      final userData = (data is Map && data.containsKey('user')) ? data['user'] : data;
      return UserModel.fromJson(userData);
    } else {
      try {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['message'] ?? 'Server error (${response.statusCode})');
      } catch (_) {
        throw Exception('Upload failed with status: ${response.statusCode}');
      }
    }
  }
}
