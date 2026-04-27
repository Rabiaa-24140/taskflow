import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class FilterBar extends StatelessWidget {
  const FilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          // ─── Statut ───
          _FilterChip(
            label: 'À faire',
            selected: provider.filterCompleted == false,
            onTap: () => provider.setFilterCompleted(
                provider.filterCompleted == false ? null : false),
          ),
          const SizedBox(width: 8),
          _FilterChip(
            label: 'Terminé',
            selected: provider.filterCompleted == true,
            onTap: () => provider.setFilterCompleted(
                provider.filterCompleted == true ? null : true),
          ),
          const SizedBox(width: 8),

          // ─── Priorités ───
          ...Priority.values.map((p) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterChip(
                label: p.label,
                selected: provider.filterPriority == p,
                dotColor: p.color,
                onTap: () => provider.setFilterPriority(
                    provider.filterPriority == p ? null : p),
              ),
            );
          }),

          // ─── Catégories ───
          ...Category.values.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: _FilterChip(
                label: '${cat.emoji} ${cat.label}',
                selected: provider.filterCategory == cat,
                onTap: () => provider.setFilterCategory(
                    provider.filterCategory == cat ? null : cat),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? scheme.primary : scheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outline,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dotColor != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                    shape: BoxShape.circle, color: dotColor),
              ),
              const SizedBox(width: 5),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: selected ? scheme.onPrimary : scheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}