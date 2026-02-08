import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class UserProfileService {
  final FirebaseAuth _auth;
  final FirebaseDatabase _db;

  UserProfileService({FirebaseAuth? auth, FirebaseDatabase? database})
      : _auth = auth ?? FirebaseAuth.instance,
        _db = database ?? FirebaseDatabase.instance;

  DatabaseReference _userRef(String uid) {
    return _db.ref('users/$uid/profile');
  }

  Future<void> updateProfile({
    required String name,
    String role = 'Student',
    String? bio,
    String? phone,
    String? email,
    String? avatar, // store preset avatar key (emoji/name)
  }) async {
    final user = _auth.currentUser;
    if (user == null) return;

    try {
      // Update Auth displayName
      await user.updateDisplayName(name);
      await user.reload();

      // Update Realtime DB profile
      await _userRef(user.uid).set({
        'name': name,
        'role': role,
        'email': email ?? user.email,
        'bio': bio,
        'phone': phone,
        'avatar': avatar,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      // If Firebase Auth update fails, still update the database
      await _userRef(user.uid).set({
        'name': name,
        'role': role,
        'email': email ?? user.email,
        'bio': bio,
        'phone': phone,
        'avatar': avatar,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<Map<String, dynamic>?> fetchProfile() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final snap = await _userRef(user.uid).get();
    if (!snap.exists || snap.value == null) return null;
    return Map<String, dynamic>.from(snap.value as Map);
  }
}
