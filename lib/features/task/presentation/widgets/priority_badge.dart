import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/task.dart';

class PriorityBadge extends StatelessWidget {
  final TaskPriority priority;

  const PriorityBadge({super.key, required this.priority});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    String label;

    switch (priority) {
      case TaskPriority.high:
        bg = AppColors.priorityHighBg;
        fg = AppColors.priorityHigh;
        label = 'High';
        break;
      case TaskPriority.medium:
        bg = AppColors.priorityMediumBg;
        fg = AppColors.priorityMedium;
        label = 'Medium';
        break;
      case TaskPriority.low:
        bg = AppColors.priorityLowBg;
        fg = AppColors.priorityLow;
        label = 'Low';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: fg,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
