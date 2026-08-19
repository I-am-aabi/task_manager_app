import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_local_datasource.dart';
import '../datasources/task_remote_datasource.dart';
import '../models/task_model.dart';
import '../../../../core/network/connectivity_service.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskLocalDataSource localDataSource;
  final TaskRemoteDataSource remoteDataSource;
  final ConnectivityService connectivityService;

  TaskRepositoryImpl({
    required this.localDataSource,
    required this.remoteDataSource,
    required this.connectivityService,
  });

  @override
  Future<List<Task>> getTasks() async {
    final localModels = await localDataSource.getTasks();

    final isOnline = await connectivityService.checkConnection();
    if (isOnline) {
      final remoteModels = await remoteDataSource.getTasks();
      if (remoteModels.isNotEmpty) {
        for (final remoteTask in remoteModels) {
          await localDataSource.saveTask(remoteTask);
        }
        return List<Task>.from(await localDataSource.getTasks());
      }
    }

    return List<Task>.from(localModels);
  }

  @override
  Future<void> createTask(Task task) async {
    final isOnline = await connectivityService.checkConnection();
    final syncStatus = isOnline ? TaskSyncStatus.synced : TaskSyncStatus.pendingSync;
    
    final model = TaskModel.fromEntity(task.copyWith(syncStatus: syncStatus));
    await localDataSource.saveTask(model);

    if (isOnline) {
      final success = await remoteDataSource.saveTask(model);
      if (!success) {
        await localDataSource.saveTask(
          TaskModel.fromEntity(task.copyWith(syncStatus: TaskSyncStatus.pendingSync)),
        );
      }
    }
  }

  @override
  Future<void> updateTask(Task task) async {
    final isOnline = await connectivityService.checkConnection();
    final syncStatus = isOnline ? TaskSyncStatus.synced : TaskSyncStatus.pendingSync;

    final model = TaskModel.fromEntity(task.copyWith(syncStatus: syncStatus));
    await localDataSource.saveTask(model);

    if (isOnline) {
      final success = await remoteDataSource.saveTask(model);
      if (!success) {
        await localDataSource.saveTask(
          TaskModel.fromEntity(task.copyWith(syncStatus: TaskSyncStatus.pendingSync)),
        );
      }
    }
  }

  @override
  Future<void> deleteTask(String id) async {
    final isOnline = await connectivityService.checkConnection();

    if (isOnline) {
      final success = await remoteDataSource.deleteTask(id);
      if (success) {
        await localDataSource.deleteTask(id);
      } else {
        await localDataSource.markPendingDelete(id);
      }
    } else {
      await localDataSource.markPendingDelete(id);
    }
  }

  @override
  Future<void> syncPendingTasks() async {
    final isOnline = await connectivityService.checkConnection();
    if (!isOnline) return;

    final pendingTasks = await localDataSource.getPendingTasks();
    for (final task in pendingTasks) {
      if (task.syncStatus == TaskSyncStatus.pendingDelete) {
        final success = await remoteDataSource.deleteTask(task.id);
        if (success) {
          await localDataSource.deleteTask(task.id);
        }
      } else if (task.syncStatus == TaskSyncStatus.pendingSync) {
        final syncedTask = TaskModel.fromEntity(
          task.copyWith(syncStatus: TaskSyncStatus.synced),
        );
        final success = await remoteDataSource.saveTask(syncedTask);
        if (success) {
          await localDataSource.saveTask(syncedTask);
        }
      }
    }
  }
}
