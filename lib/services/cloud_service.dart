import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

/// Each user's data lives under users/{uid}. Objects are stored as JSON text
/// because Firestore does not allow a list inside a list.
class CloudService {
  DocumentReference<Map<String, dynamic>>? get _user {
    // Tests run without Firebase; all operations become no-ops there.
    if (Firebase.apps.isEmpty) return null;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  Future<List<String>> readAll(String folder) async {
    try {
      final snapshot = await _user?.collection(folder).get();
      return [for (final d in snapshot?.docs ?? []) d.data()['json'] as String];
    } catch (_) {
      // Offline with no cache: report no data instead of failing.
      return [];
    }
  }

  // Writes are not awaited, so scoring keeps working without internet.
  void write(String folder, String id, String json) {
    _user?.collection(folder).doc(id).set({'json': json});
  }

  void delete(String folder, String id) {
    _user?.collection(folder).doc(id).delete();
  }
}