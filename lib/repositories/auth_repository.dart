import 'package:firebase_auth/firebase_auth.dart';

import '../core/services/auth_service.dart';
import '../core/services/firestore_service.dart';
import '../core/services/media_service.dart';
import '../core/services/local_profile_store.dart';

class AuthRepository {
  AuthRepository(this.auth, this.store, this.media);
  final AuthService auth;
  final FirestoreService store;
  final MediaService media;

  Future<bool> signIn(PhoneAuthCredential credential) async {
    final result = await auth.signIn(credential);
    return result.additionalUserInfo?.isNewUser ?? false;
  }

  Future<void> deleteAccount(PhoneAuthCredential credential) async {
    final user = auth.auth.currentUser!;
    await auth.reauthenticate(credential);
    await media.deleteUserImages(user.uid);
    await store.deleteUser(user.uid);
    await auth.deleteCurrentUser();
    await LocalProfileStore.instance.delete(user.uid);
  }
}
