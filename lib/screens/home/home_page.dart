import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../routes/app_routes.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  late final TextEditingController _searchCtrl;

  @override
  void initState() {
    super.initState();
    _searchCtrl = TextEditingController(text: ref.read(taskSearchProvider));
    _searchCtrl.addListener(() {
      ref.read(taskSearchProvider.notifier).state = _searchCtrl.text;
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Color _colorForCategory(TaskCategory c) {
    switch (c) {
      case TaskCategory.important:
        return Colors.red.shade400;
      case TaskCategory.urgent:
        return Colors.orange.shade600;
      case TaskCategory.notImportantAndNotUrgent:
      default:
        return Colors.blueGrey.shade400;
    }
  }

  String _formatDueDate(DateTime? dueAt) {
    if (dueAt == null) return '';
    return "Due: ${DateFormat('d MMM yyyy, HH:mm').format(dueAt)}";
  }

  Future<void> _confirmAndDelete(BuildContext context, String taskId) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete task?'),
        content: const Text('Are you sure you want to delete this task? This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    ) ??
        false;

    if (!ok) return;

    try {
      await ref.read(taskServiceProvider).deleteTask(taskId);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Task deleted')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error deleting task: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Todo Task App'),
        backgroundColor: AppColors.primary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search field with consistent styling
            TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: AppColors.primary),
                  onPressed: () {
                    _searchCtrl.clear();
                    ref.read(taskSearchProvider.notifier).state = '';
                  },
                ),
                filled: true,
                fillColor: AppColors.cardBackground,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              ),
            ),

            const SizedBox(height: 12),

            // Task list
            Expanded(
              child: tasks.isEmpty
                  ? Center(
                child: Text(
                  'No tasks yet. Tap + to add one.',
                  style: AppStyles.body.copyWith(color: AppColors.textSecondary),
                ),
              )
                  : ListView.separated(
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, i) {
                  final t = tasks[i];

                  return Card(
                    elevation: 1,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    child: ListTile(
                      key: ValueKey(t.id),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      leading: Container(
                        width: 10,
                        height: 50,
                        decoration: BoxDecoration(
                          color: _colorForCategory(t.category),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      title: Text(t.title, style: AppStyles.heading2),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (t.description.isNotEmpty) Text(t.description, style: AppStyles.body),
                          if (t.dueAt != null)
                            Text(
                              _formatDueDate(t.dueAt),
                              style: const TextStyle(
                                color: Colors.grey,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                        ],
                      ),
                      isThreeLine: (t.description.isNotEmpty || t.dueAt != null),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'edit') {
                            Navigator.pushNamed(context, AppRoutes.editTask, arguments: t.id);
                          } else if (value == 'delete') {
                            await _confirmAndDelete(context, t.id);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'delete', child: Text('Delete')),
                        ],
                      ),
                      onTap: () {
                        Navigator.pushNamed(context, AppRoutes.editTask, arguments: t.id);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.pushNamed(context, AppRoutes.addTask),
        child: const Icon(Icons.add),
      ),
    );
  }
}
