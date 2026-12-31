import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl = '',
    this.phone = '',
  });

  final String uid;
  final String name;
  final String email;
  final String photoUrl;
  final String phone;

  factory AppUser.fromMap(Map<String, dynamic> data) => AppUser(
    uid: data['uid'] as String,
    name: data['name'] as String? ?? '',
    email: data['email'] as String? ?? '',
    photoUrl: data['photoUrl'] as String? ?? '',
    phone: data['phone'] as String? ?? '',
  );

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'name': name,
    'email': email,
    'photoUrl': photoUrl,
    'phone': phone,
    'updatedAt': FieldValue.serverTimestamp(),
  };
}
