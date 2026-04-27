import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/task_provider.dart';
import '../widgets/task_tile.dart';
import '../widgets/stats_card.dart';
import '../widgets/filter_bar.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TaskProvider>();
    final tasks = provider.filteredTasks;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: scheme.surfaceContainerHighest.withValues(),
      appBar: AppBar(
        title: const Text(
          'TaskFlow',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24),
        ),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              provider.themeMode == ThemeMode.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: provider.toggleTheme,
            tooltip: 'Changer le thème',
          ),
        ],
      ),
      body: Column(
        children: [
          // ─── Stats Card ───
          const StatsCard(),

          // ─── Search Bar ───
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              onChanged: provider.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Rechercher une tâche...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: provider.searchQuery.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    provider.setSearchQuery('');
                  },
                )
                    : null,
              ),
            ),
          ),

          // ─── Filter Bar ───
          const FilterBar(),

          // ─── Task List ───
          Expanded(
            child: tasks.isEmpty
                ? _buildEmptyState(provider)
                : AnimatedList(
              key: GlobalKey<AnimatedListState>(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
              initialItemCount: tasks.length,
              itemBuilder: (context, index, animation) {
                if (index >= tasks.length) return const SizedBox();
                return SlideTransition(
                  position: animation.drive(
                    Tween<Offset>(
                      begin: const Offset(1, 0),
                      end: Offset.zero,
                    ).chain(CurveTween(curve: Curves.easeOut)),
                  ),
                  child: TaskTile(
                    task: tasks[index],
                    onToggle: () =>
                        provider.toggleTask(tasks[index].id),
                    onDelete: () =>
                        _confirmDelete(context, provider, tasks[index].id),
                    onEdit: () => _openAddEdit(
                        context, task: tasks[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAddEdit(context),
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
    );
  }

  Widget _buildEmptyState(TaskProvider provider) {
    final hasFilters = provider.searchQuery.isNotEmpty ||
        provider.filterPriority != null ||
        provider.filterCategory != null ||
        provider.filterCompleted != null;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasFilters ? Icons.filter_list_off : Icons.check_circle_outline,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            hasFilters
                ? 'Aucune tâche pour ces filtres'
                : 'Aucune tâche pour l\'instant',
            style: TextStyle(
                fontSize: 18, color: Colors.grey.shade600),
          ),
          if (hasFilters) ...[
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: provider.clearFilters,
              icon: const Icon(Icons.clear),
              label: const Text('Réinitialiser les filtres'),
            )
          ],
        ],
      ),
    );
  }

  void _openAddEdit(BuildContext context, {task}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(taskToEdit: task),
      ),
    );
  }

  void _confirmDelete(
      BuildContext context, TaskProvider provider, String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer la tâche'),
        content:
        const Text('Es-tu sûr de vouloir supprimer cette tâche ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirm == true) provider.deleteTask(id);
  }
}