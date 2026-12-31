import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  AuthService(this.auth);
  final FirebaseAuth auth;

  Stream<User?> get userChanges => auth.userChanges();

  Future<void> verifyPhone({
    required String phone,
    required void Function(PhoneAuthCredential) onVerified,
    required void Function(FirebaseAuthException) onError,
    required void Function(String, int?) onCodeSent,
    required void Function(String) onTimeout,
    int? resendToken,
  }) => auth.verifyPhoneNumber(
    phoneNumber: phone,
    forceResendingToken: resendToken,
    verificationCompleted: onVerified,
    verificationFailed: onError,
    codeSent: onCodeSent,
    codeAutoRetrievalTimeout: onTimeout,
  );

  PhoneAuthCredential credential(String id, String code) =>
      PhoneAuthProvider.credential(verificationId: id, smsCode: code);

  Future<UserCredential> signIn(PhoneAuthCredential credential) =>
      auth.signInWithCredential(credential);
  Future<void> signOut() => auth.signOut();
  Future<void> reauthenticate(PhoneAuthCredential credential) async {
    await auth.currentUser!.reauthenticateWithCredential(credential);
  }

  Future<void> deleteCurrentUser() => auth.currentUser!.delete();
}
