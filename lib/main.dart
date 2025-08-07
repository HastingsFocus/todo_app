import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:wetry/screens/auth/forgot_password.dart';
import 'package:wetry/screens/auth/sign_in.dart';
import 'package:wetry/screens/auth/sign_up.dart';
import 'package:wetry/screens/auth/splash.dart';
import 'package:wetry/screens/tasks/add_task.dart';
import 'package:wetry/screens/tasks/edit_task.dart';
import 'package:wetry/screens/home/home_page.dart';
import 'package:wetry/services/notifications.dart';
import 'routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(); // Initialize Firebase
  await NotificationService.init();

  runApp(
    const ProviderScope(child: MyApp()),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager App',
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      // keep simple routes for pages that don't need dynamic args
      routes: {
        AppRoutes.splash: (_) => SplashPage(),
        AppRoutes.signUp: (_) => SignUpPage(),
        AppRoutes.signIn: (_) => SignInPage(),
        AppRoutes.forgotPassword: (_) => ForgotPasswordPage(),
        AppRoutes.home: (_) => HomePage(),
        AppRoutes.addTask: (_) => AddTaskPage(),
      },

      // handle routes that need arguments (EditTask requires taskId)
      onGenerateRoute: (settings) {
        if (settings.name == AppRoutes.editTask) {
          final arg = settings.arguments;
          if (arg is String && arg.isNotEmpty) {
            return MaterialPageRoute(
              builder: (_) => EditTaskPage(taskId: arg),
              settings: settings,
            );
          }

          // If no valid id was provided, show a fallback page or an error UI
          return MaterialPageRoute(
            builder: (_) => Scaffold(
              appBar: AppBar(title: const Text('Error')),
              body: const Center(child: Text('No task id provided')),
            ),
            settings: settings,
          );
        }

        // Unknown route fallback (optional)
        return null;
      },
    );
  }
}
