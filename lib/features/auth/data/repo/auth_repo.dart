import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthProfileException implements Exception {
  final String message;

  const AuthProfileException(this.message);

  @override
  String toString() => message;
}

class AuthRepo {
  final FirebaseAuth _firebase;
  final FirebaseFirestore _fireStore;

  AuthRepo({required this._fireStore, required this._firebase});

  /// Public registration ALWAYS creates an employee account.
  Future<UserModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final response = await _firebase.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = response.user;

    if (firebaseUser == null) {
      throw Exception('فشل إنشاء الحساب');
    }

    final user = UserModel(
      uid: firebaseUser.uid,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      role: UserRole.employee,
      createdAt: DateTime.now(),
    );

    try {
      await _fireStore.collection('users').doc(firebaseUser.uid).set({
        ...user.toJson(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      await firebaseUser.delete();
      rethrow;
    }

    return user;
  }

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final credential = await _firebase.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final firebaseUser = credential.user;

    if (firebaseUser == null) {
      throw Exception('فشل تسجيل الدخول');
    }

    return _fetchValidatedProfile(firebaseUser.uid, signOutOnInvalid: true);
  }

  Future<UserModel?> getCurrentUserProfile() async {
    final firebaseUser = _firebase.currentUser;
    if (firebaseUser == null) {
      return null;
    }

    return _fetchValidatedProfile(firebaseUser.uid, signOutOnInvalid: true);
  }

  Future<UserModel> _fetchValidatedProfile(
    String uid, {
    required bool signOutOnInvalid,
  }) async {
    final document = await _fireStore.collection('users').doc(uid).get();

    if (!document.exists || document.data() == null) {
      if (signOutOnInvalid) {
        await _firebase.signOut();
      }
      throw const AuthProfileException(
        'ملف المستخدم غير موجود في قاعدة البيانات. تواصل مع الإدارة.',
      );
    }

    final user = UserModel.fromJson(document.data()!);
    if (!UserRole.isValid(user.role)) {
      if (signOutOnInvalid) {
        await _firebase.signOut();
      }
      throw const AuthProfileException(
        'صلاحية الحساب غير صالحة. تواصل مع الإدارة.',
      );
    }

    return user;
  }

  Future<void> logout() async {
    await _firebase.signOut();
  }
}
