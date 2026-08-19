import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/filter_sort_bar.dart';
import '../widgets/sync_status_indicator.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_task_view.dart';
import 'add_edit_task_screen.dart';
import 'task_detail_screen.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.check_circle_outline_rounded, color: Colors.indigo),
            SizedBox(width: 8),
            Text(
              'TaskManager',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          const SyncStatusIndicator(),
          const SizedBox(width: 8),
          IconButton(
            icon: Icon(
              themeProvider.isDarkMode(context)
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Toggle Theme',
            onPressed: () =>
                themeProvider.toggleTheme(!themeProvider.isDarkMode(context)),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<TaskProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.tasks.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          return RefreshIndicator(
            onRefresh: () => provider.syncNow(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const FilterSortBar(),
                  const SizedBox(height: 16),
                  Expanded(
                    child: provider.tasks.isEmpty
                        ? _buildEmptyState(context, provider)
                        : ListView.builder(
                            itemCount: provider.tasks.length,
                            itemBuilder: (context, index) {
                              final task = provider.tasks[index];
                              return TaskCard(
                                task: task,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => TaskDetailScreen(taskId: task.id),
                                    ),
                                  );
                                },
                                onToggleComplete: (_) {
                                  provider.toggleTaskCompletion(task);
                                },
                                onDelete: () {
                                  _confirmDelete(context, provider, task.id);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AddEditTaskScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, TaskProvider provider) {
    if (provider.searchQuery.isNotEmpty) {
      return EmptyTaskView(
        title: 'No Matching Tasks',
        description: 'No tasks found for "${provider.searchQuery}". Try a different keyword.',
        icon: Icons.search_off_rounded,
        actionLabel: 'Clear Search',
        onAction: () => provider.setSearchQuery(''),
      );
    }

    if (provider.currentFilter == TaskFilter.pending) {
      return const EmptyTaskView(
        title: 'No Pending Tasks',
        description: 'Great job! You have completed all your pending tasks.',
        icon: Icons.task_alt_rounded,
      );
    }

    if (provider.currentFilter == TaskFilter.completed) {
      return const EmptyTaskView(
        title: 'No Completed Tasks',
        description: 'Complete some tasks to see them listed here.',
        icon: Icons.checklist_rounded,
      );
    }

    return EmptyTaskView(
      title: 'No Tasks Yet',
      description: 'Organize your work by creating your first task.',
      icon: Icons.assignment_add,
      actionLabel: 'Create Task',
      onAction: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AddEditTaskScreen(),
          ),
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, TaskProvider provider, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              provider.removeTask(id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
