// import 'package:flutter/material.dart';
// import 'core/constants/app_colors.dart';
// import 'navigation/app_router.dart';
//
// class TaskMateApp extends StatelessWidget {
//   const TaskMateApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'TaskMate',
//       debugShowCheckedModeBanner: false,
//       theme: ThemeData(
//         brightness: Brightness.dark,
//         scaffoldBackgroundColor: AppColors.background,
//         primaryColor: AppColors.primary,
//         fontFamily: 'Roboto',
//         appBarTheme: const AppBarTheme(
//           backgroundColor: AppColors.background,
//           elevation: 0,
//           centerTitle: true,
//           iconTheme: IconThemeData(color: AppColors.textPrimary),
//         ),
//         inputDecorationTheme: InputDecorationTheme(
//           filled: true,
//           fillColor: AppColors.fieldBackground,
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: AppColors.fieldBorder),
//           ),
//           enabledBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: AppColors.fieldBorder),
//           ),
//           focusedBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: AppColors.primary, width: 2),
//           ),
//           errorBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: AppColors.error, width: 1.5),
//           ),
//           focusedErrorBorder: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: const BorderSide(color: AppColors.error, width: 2),
//           ),
//           hintStyle: const TextStyle(color: AppColors.hintText),
//           errorStyle: const TextStyle(color: AppColors.error, fontSize: 12),
//           contentPadding: const EdgeInsets.symmetric(
//             horizontal: 16,
//             vertical: 16,
//           ),
//         ),
//       ),
//       initialRoute: AppRouter.login,
//       onGenerateRoute: AppRouter.generateRoute,
//     );
//   }
// }