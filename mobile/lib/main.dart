import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/register_screen.dart';
import 'features/tasks/screens/task_list_screen.dart';
import 'features/tasks/screens/task_form_screen.dart';
import 'features/tasks/models/task_model.dart';

void main() {
  runApp(const ProviderScope(child: TaskManagementApp()));
}

class TaskManagementApp extends ConsumerWidget {
  const TaskManagementApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    final router = GoRouter(
      initialLocation: '/login',
      redirect: (context, state) {
        final isAuth = authState == AuthState.authenticated;
        final isAuthFlow = state.matchedLocation == '/login' || state.matchedLocation == '/register';

        if (authState == AuthState.initial || authState == AuthState.loading) return null;

        if (!isAuth && !isAuthFlow) return '/login';
        if (isAuth && isAuthFlow) return '/tasks';
        return null;
      },
      routes: [
        GoRoute(
          path: '/login',
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) => const RegisterScreen(),
        ),
        GoRoute(
          path: '/tasks',
          builder: (context, state) => const TaskListScreen(),
        ),
        GoRoute(
          path: '/tasks/new',
          builder: (context, state) => const TaskFormScreen(),
        ),
        GoRoute(
          path: '/tasks/edit',
          builder: (context, state) {
            final task = state.extra as TaskModel?;
            return TaskFormScreen(existingTask: task);
          },
        ),
      ],
    );

    return MaterialApp.router(
      title: 'Task Management',
      theme: ThemeData(
        primarySwatch: Colors.deepPurple,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      routerConfig: router,
    );
  }
}
