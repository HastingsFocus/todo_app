// lib/models/task.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskCategory {
  important,
  urgent,
  notImportantAndNotUrgent,
}

class Task {
  final String id;
  final String title;
  final String description;
  final TaskCategory category;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? dueAt;
  final bool completed;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.category = TaskCategory.notImportantAndNotUrgent,
    required this.createdAt,
    this.updatedAt,
    this.dueAt,
    this.completed = false,
  });

  /// Backwards-compatible getter your UI expects
  bool get isCompleted => completed;

  /// Create Task from a Firestore document snapshot
  factory Task.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};

    // category might be stored as a string (name) or an int (index).
    TaskCategory category = TaskCategory.notImportantAndNotUrgent;
    final dynamic catRaw = data['category'];
    if (catRaw is String) {
      category = _categoryFromString(catRaw);
    } else if (catRaw is int) {
      if (catRaw >= 0 && catRaw < TaskCategory.values.length) {
        category = TaskCategory.values[catRaw];
      }
    }

    // createdAt / updatedAt / dueAt can be Firestore Timestamps or ISO strings (be defensive)
    DateTime? _tsToDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is String) {
        try {
          return DateTime.parse(v);
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    final createdAt = _tsToDate(data['createdAt']) ?? DateTime.now();
    final updatedAt = _tsToDate(data['updatedAt']);
    final dueAt = _tsToDate(data['dueAt']);

    final completed = data['completed'] as bool? ?? false;

    return Task(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      category: category,
      createdAt: createdAt,
      updatedAt: updatedAt,
      dueAt: dueAt,
      completed: completed,
    );
  }

  /// Convert to a Map suitable for Firestore (timestamps where appropriate)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      // store category as name for readability; you can switch to index if preferred
      'category': category.name,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'dueAt': dueAt != null ? Timestamp.fromDate(dueAt!) : null,
      'completed': completed,
    };
  }

  /// Optional: create from a plain map (e.g., non-Firestore payloads)
  factory Task.fromMap(Map<String, dynamic> map, String id) {
    DateTime? _parseDate(dynamic v) {
      if (v == null) return null;
      if (v is Timestamp) return v.toDate();
      if (v is String) {
        try {
          return DateTime.parse(v);
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    final dynamic catRaw = map['category'];
    TaskCategory category = TaskCategory.notImportantAndNotUrgent;
    if (catRaw is String) {
      category = _categoryFromString(catRaw);
    } else if (catRaw is int) {
      if (catRaw >= 0 && catRaw < TaskCategory.values.length) {
        category = TaskCategory.values[catRaw];
      }
    }

    return Task(
      id: id,
      title: map['title'] as String? ?? '',
      description: map['description'] as String? ?? '',
      category: category,
      createdAt: _parseDate(map['createdAt']) ?? DateTime.now(),
      updatedAt: _parseDate(map['updatedAt']),
      dueAt: _parseDate(map['dueAt']),
      completed: map['completed'] as bool? ?? false,
    );
  }

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskCategory? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dueAt,
    bool? completed,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dueAt: dueAt ?? this.dueAt,
      completed: completed ?? this.completed,
    );
  }

  static TaskCategory _categoryFromString(String? s) {
    switch (s) {
      case 'important':
        return TaskCategory.important;
      case 'urgent':
        return TaskCategory.urgent;
      case 'notImportantAndNotUrgent':
        return TaskCategory.notImportantAndNotUrgent;
      default:
        return TaskCategory.notImportantAndNotUrgent;
    }
  }
}
