import 'package:firebase_database/firebase_database.dart';

class AchievementRemoteService {
  final FirebaseDatabase _db;
  AchievementRemoteService({FirebaseDatabase? database})
      : _db = database ?? FirebaseDatabase.instance;

  DatabaseReference _ref(String userId) {
    final r = _db.ref('users/$userId/achievements');
    return r;
  }

  Future<void> setEarned(
      String userId, String achievementId, bool earned) async {
    await _ref(userId)
        .child(achievementId)
        .set({'earned': earned, 'updatedAt': DateTime.now().toIso8601String()});
  }

  Future<Map<String, bool>> fetchAll(String userId) async {
    final s = await _ref(userId).get();
    if (!s.exists || s.value == null) return {};
    final map = Map<String, dynamic>.from(s.value as Map);
    return map.map((key, value) =>
        MapEntry(key, (value as Map)['earned'] as bool? ?? false));
  }
}
