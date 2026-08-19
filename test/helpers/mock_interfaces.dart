import 'package:task_manager_app/features/task/data/models/task_model.dart';

/// Abstract interface for the local datasource — allows mocking in tests.
abstract class ITaskLocalDataSource {
  Future<List<TaskModel>> getTasks();
  Future<List<TaskModel>> getPendingTasks();
  Future<void> saveTask(TaskModel task);
  Future<void> deleteTask(String id);
  Future<void> markPendingDelete(String id);
}
