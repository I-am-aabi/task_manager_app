import 'package:sqflite/sqflite.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/database/database_helper.dart';
import '../models/task_model.dart';
import '../../domain/entities/task.dart';

class TaskLocalDataSource {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  Future<List<TaskModel>> getTasks() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tasksTable,
      where: 'syncStatus != ?',
      whereArgs: [TaskSyncStatus.pendingDelete.name],
      orderBy: 'createdAt DESC',
    );
    return maps.map((map) => TaskModel.fromSqfliteMap(map)).toList();
  }

  Future<List<TaskModel>> getPendingTasks() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      AppConstants.tasksTable,
      where: 'syncStatus != ?',
      whereArgs: [TaskSyncStatus.synced.name],
    );
    return maps.map((map) => TaskModel.fromSqfliteMap(map)).toList();
  }

  Future<void> saveTask(TaskModel task) async {
    final db = await _dbHelper.database;
    await db.insert(
      AppConstants.tasksTable,
      task.toSqfliteMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteTask(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      AppConstants.tasksTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markPendingDelete(String id) async {
    final db = await _dbHelper.database;
    await db.update(
      AppConstants.tasksTable,
      {'syncStatus': TaskSyncStatus.pendingDelete.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
