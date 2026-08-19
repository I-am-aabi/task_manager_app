import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/task/data/models/task_model.dart';
import 'package:task_manager_app/features/task/domain/entities/task.dart';

void main() {
  test('TaskModel serializes and deserializes correctly with SQLite map', () {
    final now = DateTime.now();
    final task = Task(
      id: '123',
      title: 'Test Task',
      description: 'Test Description',
      priority: TaskPriority.high,
      dueDate: now,
      isCompleted: false,
      createdAt: now,
      updatedAt: now,
      syncStatus: TaskSyncStatus.synced,
    );

    final model = TaskModel.fromEntity(task);
    final map = model.toSqfliteMap();

    final restoredModel = TaskModel.fromSqfliteMap(map);

    expect(restoredModel.id, equals('123'));
    expect(restoredModel.title, equals('Test Task'));
    expect(restoredModel.priority, equals(TaskPriority.high));
    expect(restoredModel.isCompleted, isFalse);
  });
}
