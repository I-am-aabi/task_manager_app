import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';

class FilterSortBar extends StatelessWidget {
  const FilterSortBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TaskProvider>(context);

    return Column(
      children: [
        TextField(
          onChanged: provider.setSearchQuery,
          decoration: InputDecoration(
            hintText: 'Search tasks by title or description...',
            prefixIcon: const Icon(Icons.search_rounded),
            suffixIcon: provider.searchQuery.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () => provider.setSearchQuery(''),
                  )
                : null,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChipItem(
                      label: 'All (${provider.totalCount})',
                      isSelected: provider.currentFilter == TaskFilter.all,
                      onSelected: () => provider.setFilter(TaskFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'Pending (${provider.pendingCount})',
                      isSelected: provider.currentFilter == TaskFilter.pending,
                      onSelected: () => provider.setFilter(TaskFilter.pending),
                    ),
                    const SizedBox(width: 8),
                    _FilterChipItem(
                      label: 'Completed (${provider.completedCount})',
                      isSelected: provider.currentFilter == TaskFilter.completed,
                      onSelected: () => provider.setFilter(TaskFilter.completed),
                    ),
                  ],
                ),
              ),
            ),
            PopupMenuButton<TaskSortOption>(
              icon: const Icon(Icons.sort_rounded),
              tooltip: 'Sort tasks',
              onSelected: provider.setSortOption,
              itemBuilder: (context) => [
                CheckedPopupMenuItem(
                  value: TaskSortOption.dueDate,
                  checked: provider.currentSort == TaskSortOption.dueDate,
                  child: const Text('Due Date'),
                ),
                CheckedPopupMenuItem(
                  value: TaskSortOption.priority,
                  checked: provider.currentSort == TaskSortOption.priority,
                  child: const Text('Priority'),
                ),
                CheckedPopupMenuItem(
                  value: TaskSortOption.createdDate,
                  checked: provider.currentSort == TaskSortOption.createdDate,
                  child: const Text('Created Date'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterChipItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onSelected;

  const _FilterChipItem({
    required this.label,
    required this.isSelected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onSelected(),
      selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
      labelStyle: TextStyle(
        color: isSelected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurface.withValues(alpha: 0.7),
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}
