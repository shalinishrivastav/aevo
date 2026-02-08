import 'package:firebase_database/firebase_database.dart';
import '../models/task.dart';

class TaskRemoteService {
  final FirebaseDatabase _db;
  TaskRemoteService({FirebaseDatabase? database})
      : _db = database ?? FirebaseDatabase.instance;

  DatabaseReference _userTasksRef(String userId) {
    final ref = _db.ref('users/$userId/tasks');
    return ref;
  }

  Future<void> upsertTask(String userId, Task task) async {
    await _userTasksRef(userId).child(task.id).set(task.toFirebaseMap());
  }

  Future<void> deleteTask(String userId, String id) async {
    await _userTasksRef(userId).child(id).remove();
  }

  Future<List<Task>> fetchAll(String userId) async {
    final snap = await _userTasksRef(userId).get();
    if (!snap.exists || snap.value == null) return [];
    final data = Map<String, dynamic>.from(snap.value as Map);
    return data.entries
        .map((e) => Task.fromFirebaseMap(
            e.key, Map<String, dynamic>.from(e.value as Map)))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Stream<List<Task>> watchAll(String userId) {
    return _userTasksRef(userId).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <Task>[];
      }
      final data = Map<String, dynamic>.from(event.snapshot.value as Map);
      final tasks = data.entries
          .map((e) => Task.fromFirebaseMap(
              e.key, Map<String, dynamic>.from(e.value as Map)))
          .toList();
      tasks.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return tasks;
    });
  }
}
