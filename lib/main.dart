import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/task_provider.dart';
import 'providers/note_provider.dart';
import 'repositories/user_repository.dart';
import 'repositories/task_repository.dart';
import 'repositories/note_repository.dart';
import 'screens/splash_screen.dart';
import 'screens/notification_service.dart';

void main() async {
  // 1. Ensure Flutter framework binds properly before async actions
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Load localized timezone notification schedulers
  await NotificationService.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        Provider<UserRepository>(create: (_) => SqliteUserRepository()),
        Provider<TaskRepository>(create: (_) => SqliteTaskRepository()),
        Provider<NoteRepository>(create: (_) => SqliteNoteRepository()),
        ChangeNotifierProxyProvider<UserRepository, AuthProvider>(
          create: (context) => AuthProvider(
            userRepository: context.read<UserRepository>(),
          ),
          update: (context, repo, prev) => prev ?? AuthProvider(userRepository: repo),
        ),
        ChangeNotifierProxyProvider<TaskRepository, TaskProvider>(
          create: (context) => TaskProvider(
            taskRepository: context.read<TaskRepository>(),
          ),
          update: (context, repo, prev) => prev ?? TaskProvider(taskRepository: repo),
        ),
        ChangeNotifierProxyProvider<NoteRepository, NoteProvider>(
          create: (context) => NoteProvider(
            noteRepository: context.read<NoteRepository>(),
          ),
          update: (context, repo, prev) => prev ?? NoteProvider(noteRepository: repo),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Task Manager',
      themeMode: themeProvider.isDark ? ThemeMode.dark : ThemeMode.light,
      
      // Beautiful HSL-seeded Material3 Light Palette
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.deepPurple,
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),

      // Premium visual HSL Dark Theme
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.deepPurple,
        scaffoldBackgroundColor: const Color(0xFF0F0C1B),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
        ),
      ),

      home: const SplashScreen(),
    );
  }
}