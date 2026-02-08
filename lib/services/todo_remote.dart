import 'package:firebase_database/firebase_database.dart';
import '../models/todo_item.dart';

class TodoRemoteService {
  final FirebaseDatabase _db;
  TodoRemoteService({FirebaseDatabase? database})
      : _db = database ?? FirebaseDatabase.instance;

  DatabaseReference _ref(String userId) {
    final r = _db.ref('users/$userId/todos');
    return r;
  }

  Future<void> upsert(String userId, TodoItem item) async {
    await _ref(userId).child(item.id).set(item.toFirebaseMap());
  }

  Future<void> delete(String userId, String id) async {
    await _ref(userId).child(id).remove();
  }

  Future<List<TodoItem>> fetchAll(String userId) async {
    final s = await _ref(userId).get();
    if (!s.exists || s.value == null) return [];
    final map = Map<String, dynamic>.from(s.value as Map);
    final list = map.entries
        .map((e) => TodoItem.fromFirebaseMap(
            e.key, Map<String, dynamic>.from(e.value as Map)))
        .toList();
    return list;
  }

  Stream<List<TodoItem>> watchAll(String userId) {
    return _ref(userId).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <TodoItem>[];
      }
      final map = Map<String, dynamic>.from(event.snapshot.value as Map);
      final list = map.entries
          .map((e) => TodoItem.fromFirebaseMap(
              e.key, Map<String, dynamic>.from(e.value as Map)))
          .toList();
      return list;
    });
  }
}
