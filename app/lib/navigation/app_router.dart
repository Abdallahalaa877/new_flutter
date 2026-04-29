// import 'package:flutter/material.dart';
// // import '../features/auth/screens/login_screen.dart';
// // import '../features/auth/screens/signup_screen.dart';
// // import '../features/tasks/screens/task_screen.dart';
// // import '../features/profile/screens/profile_screen.dart';
//
// class AppRouter {
//   static const String login = '/login';
//   static const String signup = '/signup';
//   static const String tasks = '/tasks';
//   static const String profile = '/profile';
//
//   static Route<dynamic> generateRoute(RouteSettings settings) {
//     switch (settings.name) {
//       case login:
//         return _buildRoute(const LoginScreen());
//       case signup:
//         return _buildRoute(const SignupScreen());
//       // case tasks:
//         // return _buildRoute(const TaskScreen());
//       // case profile:
//       //   return _buildRoute(const ProfileScreen());
//       // default:
//       //   return _buildRoute(const LoginScreen());
//     }
//   }
//
//   static MaterialPageRoute _buildRoute(Widget screen) {
//     return MaterialPageRoute(builder: (_) => screen);
//   }
//
//   /// Navigate and remove all previous routes (for login/logout)
//   static void navigateAndClearStack(BuildContext context, String route) {
//     Navigator.pushNamedAndRemoveUntil(context, route, (route) => false);
//   }
//
//   /// Navigate to a screen
//   static void navigateTo(BuildContext context, String route) {
//     Navigator.pushNamed(context, route);
//   }
//
//   /// Go back
//   static void goBack(BuildContext context) {
//     Navigator.pop(context);
//   }
// }