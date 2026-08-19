import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'core/network/connectivity_service.dart';
import 'core/theme/app_theme.dart';
import 'features/task/data/datasources/task_local_datasource.dart';
import 'features/task/data/datasources/task_remote_datasource.dart';
import 'features/task/data/repositories/task_repository_impl.dart';
import 'features/task/domain/usecases/create_task.dart';
import 'features/task/domain/usecases/delete_task.dart';
import 'features/task/domain/usecases/get_tasks.dart';
import 'features/task/domain/usecases/sync_tasks.dart';
import 'features/task/domain/usecases/update_task.dart';
import 'features/task/presentation/providers/task_provider.dart';
import 'features/task/presentation/providers/theme_provider.dart';
import 'features/task/presentation/screens/task_list_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final connectivityService = ConnectivityService();
  final localDataSource = TaskLocalDataSource();
  final remoteDataSource = TaskRemoteDataSource();

  final repository = TaskRepositoryImpl(
    localDataSource: localDataSource,
    remoteDataSource: remoteDataSource,
    connectivityService: connectivityService,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(
          create: (_) => TaskProvider(
            getTasks: GetTasks(repository),
            createTask: CreateTask(repository),
            updateTask: UpdateTask(repository),
            deleteTask: DeleteTask(repository),
            syncTasks: SyncTasks(repository),
            connectivityService: connectivityService,
          ),
        ),
      ],
      child: const TaskManagerApp(),
    ),
  );
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: 'Task Manager',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeProvider.themeMode,
      home: const TaskListScreen(),
    );
  }
}
