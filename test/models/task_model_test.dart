import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager_app/features/task/data/models/task_model.dart';
import 'package:task_manager_app/features/task/domain/entities/task.dart';

void main() {
  // ---------------------------------------------------------------------------
  // Helper
  // ---------------------------------------------------------------------------
  Task makeTask({
    String id = '1',
    String title = 'Test Task',
    String description = 'Test Description',
    TaskPriority priority = TaskPriority.medium,
    bool isCompleted = false,
    TaskSyncStatus syncStatus = TaskSyncStatus.synced,
    DateTime? dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    final now = DateTime(2024, 6, 1, 12);
    return Task(
      id: id,
      title: title,
      description: description,
      priority: priority,
      dueDate: dueDate ?? now,
      isCompleted: isCompleted,
      createdAt: createdAt ?? now,
      updatedAt: updatedAt ?? now,
      syncStatus: syncStatus,
    );
  }

  // ---------------------------------------------------------------------------
  // Task entity
  // ---------------------------------------------------------------------------
  group('Task entity', () {
    test('copyWith returns new instance with updated fields', () {
      final task = makeTask(title: 'Original');
      final updated = task.copyWith(title: 'Updated', isCompleted: true);

      expect(updated.title, 'Updated');
      expect(updated.isCompleted, true);
      // unchanged fields preserved
      expect(updated.id, task.id);
      expect(updated.description, task.description);
      expect(updated.priority, task.priority);
    });

    test('copyWith with no args returns identical values', () {
      final task = makeTask();
      final copy = task.copyWith();

      expect(copy.id, task.id);
      expect(copy.title, task.title);
      expect(copy.syncStatus, task.syncStatus);
    });

    test('default syncStatus is synced', () {
      final task = makeTask();
      expect(task.syncStatus, TaskSyncStatus.synced);
    });
  });

  // ---------------------------------------------------------------------------
  // TaskModel — SQLite round-trip
  // ---------------------------------------------------------------------------
  group('TaskModel SQLite serialization', () {
    test('fromEntity → toSqfliteMap → fromSqfliteMap preserves all fields', () {
      final now = DateTime(2024, 6, 1, 12);
      final task = makeTask(
        id: 'abc-123',
        title: 'My Task',
        description: 'Do something',
        priority: TaskPriority.high,
        isCompleted: true,
        syncStatus: TaskSyncStatus.pendingSync,
        dueDate: now,
        createdAt: now,
        updatedAt: now,
      );

      final model = TaskModel.fromEntity(task);
      final map = model.toSqfliteMap();
      final restored = TaskModel.fromSqfliteMap(map);

      expect(restored.id, 'abc-123');
      expect(restored.title, 'My Task');
      expect(restored.description, 'Do something');
      expect(restored.priority, TaskPriority.high);
      expect(restored.isCompleted, true);
      expect(restored.syncStatus, TaskSyncStatus.pendingSync);
      expect(restored.dueDate, now);
      expect(restored.createdAt, now);
      expect(restored.updatedAt, now);
    });

    test('isCompleted is stored as int (1/0) in SQLite map', () {
      final completed = TaskModel.fromEntity(makeTask(isCompleted: true));
      final pending = TaskModel.fromEntity(makeTask(isCompleted: false));

      expect(completed.toSqfliteMap()['isCompleted'], 1);
      expect(pending.toSqfliteMap()['isCompleted'], 0);
    });

    test('priority stored as string name', () {
      for (final p in TaskPriority.values) {
        final model = TaskModel.fromEntity(makeTask(priority: p));
        final map = model.toSqfliteMap();
        expect(map['priority'], p.name);
        final restored = TaskModel.fromSqfliteMap(map);
        expect(restored.priority, p);
      }
    });

    test('syncStatus stored as string name and round-trips all values', () {
      for (final s in TaskSyncStatus.values) {
        final model = TaskModel.fromEntity(makeTask(syncStatus: s));
        final map = model.toSqfliteMap();
        expect(map['syncStatus'], s.name);
        final restored = TaskModel.fromSqfliteMap(map);
        expect(restored.syncStatus, s);
      }
    });

    test('fromSqfliteMap falls back to medium priority on unknown value', () {
      final map = TaskModel.fromEntity(makeTask()).toSqfliteMap();
      map['priority'] = 'unknown_priority';
      final restored = TaskModel.fromSqfliteMap(map);
      expect(restored.priority, TaskPriority.medium);
    });

    test('fromSqfliteMap falls back to synced status on unknown value', () {
      final map = TaskModel.fromEntity(makeTask()).toSqfliteMap();
      map['syncStatus'] = 'unknown_status';
      final restored = TaskModel.fromSqfliteMap(map);
      expect(restored.syncStatus, TaskSyncStatus.synced);
    });
  });

  // ---------------------------------------------------------------------------
  // TaskModel — fromEntity
  // ---------------------------------------------------------------------------
  group('TaskModel.fromEntity', () {
    test('preserves syncStatus from entity', () {
      final task = makeTask(syncStatus: TaskSyncStatus.pendingDelete);
      final model = TaskModel.fromEntity(task);
      expect(model.syncStatus, TaskSyncStatus.pendingDelete);
    });

    test('creates model with all entity fields', () {
      final now = DateTime(2024, 1, 15);
      final task = makeTask(
        id: 'xyz',
        title: 'Title',
        description: 'Desc',
        priority: TaskPriority.low,
        isCompleted: false,
        dueDate: now,
        createdAt: now,
        updatedAt: now,
      );
      final model = TaskModel.fromEntity(task);
      expect(model.id, 'xyz');
      expect(model.title, 'Title');
      expect(model.description, 'Desc');
      expect(model.priority, TaskPriority.low);
      expect(model.isCompleted, false);
    });
  });
}
