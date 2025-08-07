import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/task.dart';
import '../services/task_service.dart';

// TaskService provider
final taskServiceProvider = Provider<TaskService>((ref) => TaskService());

// Stream provider that yields lists of tasks from Firestore
final tasksStreamProvider = StreamProvider<List<Task>>((ref) {
  final svc = ref.read(taskServiceProvider);
  return svc.tasksStream();
});

// Simple search query provider (string)
final taskSearchProvider = StateProvider<String>((ref) => '');

// Derived provider applying client-side filter to tasks by title/description
final taskListProvider = Provider<List<Task>>((ref) {
  final asyncTasks = ref.watch(tasksStreamProvider);
  final query = ref.watch(taskSearchProvider).toLowerCase();

  return asyncTasks.when(
    data: (tasks) {
      if (query.isEmpty) return tasks;
      return tasks.where((t) {
        final combined = '${t.title} ${t.description}'.toLowerCase();
        return combined.contains(query);
      }).toList();
    },
    loading: () => [],
    error: (_, __) => [],
  );
});
