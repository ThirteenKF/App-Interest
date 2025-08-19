import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_profile.dart';

class UserRepository {
  final FirebaseFirestore _db;
  UserRepository({FirebaseFirestore? db}) : _db = db ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection(Collections.users);

  Stream<UserProfile> watchProfile(String userId) {
    return _users.doc(userId).snapshots().map((s) {
      final data = (s.data() ?? <String, dynamic>{});
      return UserProfile.fromMap(s.id, data);
    });
  }

  Future<UserProfile?> fetchProfile(String userId) async {
    final snap = await _users.doc(userId).get();
    if (!snap.exists) return null;
    final data = (snap.data() ?? <String, dynamic>{});
    return UserProfile.fromMap(snap.id, data);
  }

  Future<void> createOrUpdate(UserProfile profile) async {
    final ref = _users.doc(profile.id);
    final existing = await ref.get();
    if (existing.exists) {
      await ref.update(profile.toMapForUpdate());
    } else {
      await ref.set(profile.toMapForWrite());
    }
  }
}


