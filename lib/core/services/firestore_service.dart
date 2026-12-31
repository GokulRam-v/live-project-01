import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/app_user.dart';

class FirestoreService {
  FirestoreService(this.db);
  final FirebaseFirestore db;
  DocumentReference<Map<String, dynamic>> user(String uid) =>
      db.collection('users').doc(uid);

  Future<void> ensureUser(AppUser profile) =>
      db.runTransaction((transaction) async {
        final ref = user(profile.uid);
        final snapshot = await transaction.get(ref);
        if (!snapshot.exists) {
          transaction.set(ref, {
            ...profile.toMap(),
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      });

  Stream<AppUser?> watchUser(String uid) => user(uid).snapshots().map(
    (snapshot) => snapshot.exists ? AppUser.fromMap(snapshot.data()!) : null,
  );
  Future<void> updateUser(AppUser profile) =>
      user(profile.uid).update(profile.toMap());
  Future<void> saveInstallationId(String uid, String installationId) =>
      user(uid)
          .collection('devices')
          .doc(Uri.encodeComponent(installationId))
          .set({
            'identifierType': 'fid',
            'installationId': installationId,
            'updatedAt': FieldValue.serverTimestamp(),
          });
  Future<void> removeInstallationId(String uid, String installationId) =>
      user(uid)
          .collection('devices')
          .doc(Uri.encodeComponent(installationId))
          .delete();
  Future<void> deleteUser(String uid) async {
    final devices = await user(uid).collection('devices').get();
    final batch = db.batch();
    for (final device in devices.docs) {
      batch.delete(device.reference);
    }
    batch.delete(user(uid));
    await batch.commit();
  }
}
