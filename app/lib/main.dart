import 'package:app/features/profile/screens/profile_screen.dart';
import 'package:app/features/task/providers/task_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/task/screens/task_sreen.dart';


void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TaskProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login':  (context) => const LoginScreen(),
        '/signup': (context) => const SignupScreen(),
        '/home':   (context) => const TaskScreen(),
        '/profile':   (context) => const ProfileScreen(),

      },
    );
  }
}
