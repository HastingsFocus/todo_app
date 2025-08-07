import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/gradient_background.dart';

class EditTaskPage extends ConsumerStatefulWidget {
  final String taskId;
  const EditTaskPage({Key? key, required this.taskId}) : super(key: key);

  @override
  ConsumerState<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends ConsumerState<EditTaskPage> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  TaskCategory category = TaskCategory.notImportantAndNotUrgent;

  bool isLoading = true;
  bool isSaving = false;

  DateTime? dueDate;
  TimeOfDay? dueTime;

  // Preserve original createdAt so we don't overwrite it when updating
  DateTime? _originalCreatedAt;

  // Field error holders (manual validation because CustomTextField is a plain TextField)
  String? titleError;
  String? dueError;

  @override
  void initState() {
    super.initState();
    _loadTask();
  }

  Future<void> _loadTask() async {
    setState(() => isLoading = true);
    final svc = ref.read(taskServiceProvider);
    final task = await svc.getTaskById(widget.taskId);
    if (task != null) {
      titleCtrl.text = task.title;
      descCtrl.text = task.description;
      category = task.category;
      _originalCreatedAt = task.createdAt;
      if (task.dueAt != null) {
        dueDate = DateTime(task.dueAt!.year, task.dueAt!.month, task.dueAt!.day);
        dueTime = TimeOfDay(hour: task.dueAt!.hour, minute: task.dueAt!.minute);
      }
    }
    if (mounted) setState(() => isLoading = false);
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => dueDate = picked);
  }

  Future<void> _pickDueTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: dueTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => dueTime = picked);
  }

  DateTime? _combinedDueDateTime() {
    if (dueDate == null || dueTime == null) return null;
    return DateTime(
      dueDate!.year,
      dueDate!.month,
      dueDate!.day,
      dueTime!.hour,
      dueTime!.minute,
    );
  }

  bool _isDueInFuture(DateTime due) => due.isAfter(DateTime.now());

  bool _validateFields() {
    bool ok = true;
    setState(() {
      titleError = null;
      dueError = null;
    });

    if (titleCtrl.text.trim().isEmpty) {
      titleError = 'Enter title';
      ok = false;
    }

    final combined = _combinedDueDateTime();
    if (combined == null) {
      dueError = 'Select both due date and time';
      // It's okay to allow null due (if your app should allow tasks without due date).
      // But to keep parity with previous behavior we require both here.
      ok = false;
    } else if (!_isDueInFuture(combined)) {
      final now = DateTime.now();
      if (combined.year == now.year && combined.month == now.month && combined.day == now.day) {
        dueError = 'Selected time has already passed today';
      } else {
        dueError = 'Selected due date/time is in the past';
      }
      ok = false;
    }

    if (!ok) setState(() {});
    return ok;
  }

  Future<void> _save() async {
    if (!_validateFields()) return;

    final combined = _combinedDueDateTime()!;

    setState(() => isSaving = true);

    // Build updated task, preserving original createdAt if available
    final updated = Task(
      id: widget.taskId,
      title: titleCtrl.text.trim(),
      description: descCtrl.text.trim(),
      category: category,
      createdAt: _originalCreatedAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      dueAt: combined,
      completed: false, // keep existing completed state if you want; adjust as needed
    );

    try {
      await ref.read(taskServiceProvider).updateTask(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Task updated')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final dueDateLabel = dueDate == null
        ? 'Select Due Date'
        : 'Due: ${dueDate!.toLocal().toString().split(' ')[0]}';
    final dueTimeLabel = dueTime == null ? 'Select Due Time' : dueTime!.format(context);

    return GradientBackground.soft(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Edit Task'),
          backgroundColor: AppColors.primary,
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Title', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                CustomTextField(controller: titleCtrl, hintText: 'Task title'),
                if (titleError != null) ...[
                  const SizedBox(height: 6),
                  Text(titleError!, style: TextStyle(color: AppColors.error, fontSize: 13)),
                ],
                const SizedBox(height: 16),

                Text('Description', style: AppStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Optional description',
                    filled: true,
                    fillColor: AppColors.cardBackground,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  ),
                ),
                const SizedBox(height: 16),

                Text('Category', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('Important'),
                      selected: category == TaskCategory.important,
                      onSelected: (_) => setState(() => category = TaskCategory.important),
                      selectedColor: AppColors.success.withOpacity(0.15),
                    ),
                    ChoiceChip(
                      label: const Text('Urgent'),
                      selected: category == TaskCategory.urgent,
                      onSelected: (_) => setState(() => category = TaskCategory.urgent),
                      selectedColor: AppColors.warning.withOpacity(0.15),
                    ),
                    ChoiceChip(
                      label: const Text('Not important & not urgent'),
                      selected: category == TaskCategory.notImportantAndNotUrgent,
                      onSelected: (_) =>
                          setState(() => category = TaskCategory.notImportantAndNotUrgent),
                      selectedColor: AppColors.primaryLight.withOpacity(0.15),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                Text('Due date & time', style: AppStyles.heading2.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDueDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today),
                              const SizedBox(width: 10),
                              Expanded(child: Text(dueDateLabel)),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: InkWell(
                        onTap: _pickDueTime,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                          decoration: BoxDecoration(
                            color: AppColors.cardBackground,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.access_time),
                              const SizedBox(width: 10),
                              Expanded(child: Text(dueTimeLabel)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                if (dueError != null) ...[
                  const SizedBox(height: 8),
                  Text(dueError!, style: TextStyle(color: AppColors.error, fontSize: 13)),
                ],

                const SizedBox(height: 24),

                isSaving
                    ? const Center(child: CircularProgressIndicator())
                    : SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    label: 'Update Task',
                    onPressed: _save,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
