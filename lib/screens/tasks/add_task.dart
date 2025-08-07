import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../services/notifications.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_styles.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/gradient_background.dart';

class AddTaskPage extends ConsumerStatefulWidget {
  const AddTaskPage({Key? key}) : super(key: key);

  @override
  ConsumerState<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends ConsumerState<AddTaskPage> {
  final titleCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  TaskCategory category = TaskCategory.notImportantAndNotUrgent;
  bool isSaving = false;

  DateTime? dueDate;
  TimeOfDay? dueTime;

  // Field error holders
  String? titleError;
  String? dueError;

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDueDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: dueDate ?? now,
      firstDate: now, // don't allow picking past dates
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

    if (!ok) setState(() {}); // refresh UI to show errors
    return ok;
  }

  Future<void> _save() async {
    if (!_validateFields()) return;

    final combined = _combinedDueDateTime()!; // safe, validated above

    setState(() => isSaving = true);

    final newTask = Task(
      id: '', // Firestore will generate an ID in your service
      title: titleCtrl.text.trim(),
      description: descCtrl.text.trim(),
      category: category,
      createdAt: DateTime.now(),
      dueAt: combined,
    );

    try {
      final taskId = await ref.read(taskServiceProvider).addTask(newTask);

      if (!mounted) return;

      // Try scheduling notification (separate try/catch so task remains saved even if scheduling fails)
      try {
        await NotificationService.scheduleNotification(
          id: taskId.hashCode,
          title: 'Task Due: ${newTask.title}',
          body: 'It\'s time to do your task!',
          scheduledTime: combined,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task added and notification scheduled')),
          );
          Navigator.pop(context);
        }
      } catch (scheduleError) {
        if (mounted) {
          // Show dialog offering to open exact-alarm settings
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Enable alarms'),
              content: const Text(
                'To receive exact reminders, please allow Exact Alarms for this app in system settings.',
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await NotificationService.openExactAlarmSettings();
                  },
                  child: const Text('Open settings'),
                ),
              ],
            ),
          );

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Task added but notification could not be scheduled')),
          );

          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dueDateLabel = dueDate == null
        ? 'Select Due Date'
        : DateFormat.yMMMd().format(dueDate!.toLocal());
    final dueTimeLabel = dueTime == null ? 'Select Due Time' : dueTime!.format(context);

    return GradientBackground.soft(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Add Task'),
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
                CustomTextField(
                  controller: titleCtrl,
                  hintText: 'Task title',
                ),
                if (titleError != null) ...[
                  const SizedBox(height: 6),
                  Text(titleError!, style: TextStyle(color: AppColors.error, fontSize: 13)),
                ],
                const SizedBox(height: 16),

                Text('Description', style: AppStyles.body.copyWith(color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                // Keep description as a multi-line built-in TextField for simplicity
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
                      onSelected: (_) => setState(() => category = TaskCategory.notImportantAndNotUrgent),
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
                    label: 'Save Task',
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
