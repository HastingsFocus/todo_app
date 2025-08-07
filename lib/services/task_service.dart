import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class TaskService {
  final FirebaseFirestore _firestore;
  TaskService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _firestore.collection('tasks');

  /// Stream tasks ordered by creation date (latest first)
  Stream<List<Task>> tasksStream() {
    return _col
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Task.fromDoc(d)).toList());
  }

  /// Add a new task
  Future<String> addTask(Task task) async {
    final docRef = await _col.add(task.toMap());
    return docRef.id;
  }

  /// Update an existing task
  Future<void> updateTask(Task task) async {
    await _col.doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'category': task.category.name,
      'dueAt': task.dueAt != null
          ? Timestamp.fromDate(task.dueAt!)
          : null, // ✅ new field
      'updatedAt': Timestamp.fromDate(task.updatedAt ?? DateTime.now()),
    });
  }

  /// Delete a task
  Future<void> deleteTask(String id) async {
    await _col.doc(id).delete();
  }

  /// Get a task by ID
  Future<Task?> getTaskById(String id) async {
    final doc = await _col.doc(id).get();
    if (!doc.exists) return null;
    return Task.fromDoc(doc);
  }
}
