import 'dart:async';
import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/sync_tasks.dart';
import '../../domain/usecases/update_task.dart';
import '../../../../core/network/connectivity_service.dart';

enum TaskFilter { all, pending, completed }
enum TaskSortOption { dueDate, priority, createdDate }

class TaskProvider extends ChangeNotifier {
  final GetTasks _getTasks;
  final CreateTask _createTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final SyncTasks _syncTasks;
  final ConnectivityService _connectivityService;

  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _isSyncing = false;
  bool _isOnline = true;
  String? _errorMessage;

  String _searchQuery = '';
  TaskFilter _currentFilter = TaskFilter.all;
  TaskSortOption _currentSort = TaskSortOption.dueDate;
  bool _sortAscending = true;

  StreamSubscription<bool>? _connectivitySubscription;

  TaskProvider({
    required GetTasks getTasks,
    required CreateTask createTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
    required SyncTasks syncTasks,
    required ConnectivityService connectivityService,
  })  : _getTasks = getTasks,
        _createTask = createTask,
        _updateTask = updateTask,
        _deleteTask = deleteTask,
        _syncTasks = syncTasks,
        _connectivityService = connectivityService {
    _initConnectivityListener();
    loadTasks();
  }

  List<Task> get tasks => _filteredAndSortedTasks();
  bool get isLoading => _isLoading;
  bool get isSyncing => _isSyncing;
  bool get isOnline => _isOnline;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;
  TaskFilter get currentFilter => _currentFilter;
  TaskSortOption get currentSort => _currentSort;
  bool get sortAscending => _sortAscending;

  int get totalCount => _tasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get pendingCount => _tasks.where((t) => !t.isCompleted).length;

  void _initConnectivityListener() {
    _connectivitySubscription =
        _connectivityService.onConnectivityChanged.listen((online) {
      _isOnline = online;
      notifyListeners();
      if (online) {
        syncNow();
      }
    });
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = List<Task>.from(await _getTasks.execute());
    } catch (e) {
      _errorMessage = 'Failed to load tasks: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> syncNow() async {
    if (_isSyncing) return;
    _isSyncing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _syncTasks.execute();
      _tasks = List<Task>.from(await _getTasks.execute());

      // Notify user if tasks still couldn't be synced (e.g. Firestore rules blocking writes)
      final stillPending =
          _tasks.where((t) => t.syncStatus == TaskSyncStatus.pendingSync).length;
      if (stillPending > 0) {
        _errorMessage =
            '$stillPending task(s) could not sync — check Firestore security rules.';
      }
    } catch (e) {
      _errorMessage = 'Sync error: ${e.toString()}';
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  Future<bool> addTask({
    required String title,
    required String description,
    required TaskPriority priority,
    required DateTime dueDate,
  }) async {
    try {
      final newTask = Task(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        description: description,
        priority: priority,
        dueDate: dueDate,
        isCompleted: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      _tasks.insert(0, newTask);
      notifyListeners();

      await _createTask.execute(newTask);
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to create task';
      notifyListeners();
      return false;
    }
  }

  Future<bool> editTask(Task task) async {
    try {
      final updatedTask = task.copyWith(updatedAt: DateTime.now());
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }

      await _updateTask.execute(updatedTask);
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update task';
      notifyListeners();
      return false;
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      updatedAt: DateTime.now(),
    );
    await editTask(updatedTask);
  }

  Future<bool> removeTask(String id) async {
    try {
      _tasks.removeWhere((t) => t.id == id);
      notifyListeners();

      await _deleteTask.execute(id);
      await loadTasks();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete task';
      notifyListeners();
      return false;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilter(TaskFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void setSortOption(TaskSortOption sortOption) {
    if (_currentSort == sortOption) {
      _sortAscending = !_sortAscending;
    } else {
      _currentSort = sortOption;
      _sortAscending = true;
    }
    notifyListeners();
  }

  List<Task> _filteredAndSortedTasks() {
    List<Task> result = List.from(_tasks);

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.trim().toLowerCase();
      result = result.where((task) {
        return task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);
      }).toList();
    }

    if (_currentFilter == TaskFilter.pending) {
      result = result.where((task) => !task.isCompleted).toList();
    } else if (_currentFilter == TaskFilter.completed) {
      result = result.where((task) => task.isCompleted).toList();
    }

    result.sort((a, b) {
      int comparison = 0;
      switch (_currentSort) {
        case TaskSortOption.dueDate:
          comparison = a.dueDate.compareTo(b.dueDate);
          break;
        case TaskSortOption.priority:
          comparison = b.priority.index.compareTo(a.priority.index);
          break;
        case TaskSortOption.createdDate:
          comparison = b.createdAt.compareTo(a.createdAt);
          break;
      }
      return _sortAscending ? comparison : -comparison;
    });

    return result;
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }
}
