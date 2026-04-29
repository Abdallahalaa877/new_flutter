class ApiEndpoints {
  ApiEndpoints._();

  static const String baseUrl = 'http://10.0.2.2:3000/api';

  // Auth
  static const String login = '/auth/login';
  static const String signup = '/auth/signup';

  // Profile
  static const String profile = '/profile';
  static const String profilePhoto = '/profile/photo';

  // Tasks
  static const String tasks = '/tasks';
  // Note: Individual task endpoints usually append the ID, e.g., /tasks/$id
  static String taskById(String id) => '/tasks/$id';
  static String completeTask(String id) => '/tasks/$id/complete';
  static String favoriteTask(String id) => '/tasks/$id/fav';
  static const String favorites = '/tasks/fav';
}
