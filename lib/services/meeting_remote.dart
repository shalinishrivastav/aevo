import 'package:firebase_database/firebase_database.dart';
import '../models/meeting.dart';

class MeetingRemoteService {
  final FirebaseDatabase _db;
  MeetingRemoteService({FirebaseDatabase? database})
      : _db = database ?? FirebaseDatabase.instance;

  DatabaseReference _ref(String userId) {
    final r = _db.ref('users/$userId/meetings');
    return r;
  }

  Future<void> upsert(String userId, Meeting m) async {
    await _ref(userId).child(m.id).set(m.toFirebaseMap());
  }

  Future<void> delete(String userId, String id) async {
    await _ref(userId).child(id).remove();
  }

  Future<List<Meeting>> fetchAll(String userId) async {
    final s = await _ref(userId).get();
    if (!s.exists || s.value == null) return [];
    final map = Map<String, dynamic>.from(s.value as Map);
    final list = map.entries
        .map((e) => Meeting.fromFirebaseMap(
            e.key, Map<String, dynamic>.from(e.value as Map)))
        .toList();
    list.sort((a, b) => a.startAt.compareTo(b.startAt));
    return list;
  }

  Stream<List<Meeting>> watchAll(String userId) {
    return _ref(userId).onValue.map((event) {
      if (!event.snapshot.exists || event.snapshot.value == null) {
        return <Meeting>[];
      }
      final map = Map<String, dynamic>.from(event.snapshot.value as Map);
      final list = map.entries
          .map((e) => Meeting.fromFirebaseMap(
              e.key, Map<String, dynamic>.from(e.value as Map)))
          .toList();
      list.sort((a, b) => a.startAt.compareTo(b.startAt));
      return list;
    });
  }
}
