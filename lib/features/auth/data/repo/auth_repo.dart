
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthRepo {
  final FirebaseAuth _firebase;
  final FirebaseFirestore _fireStore;

  AuthRepo({
    required FirebaseFirestore fireStore,
    required FirebaseAuth firebase,
  }) : _fireStore = fireStore,
       _firebase = firebase;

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
      throw Exception("فشل إنشاء الحساب");
    }

    final user = UserModel(
      uid: firebaseUser.uid,
      name: name.trim(),
      phone: phone.trim(),
      email: email.trim(),
      role: "employee",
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

    final document = await _fireStore
        .collection('users')
        .doc(firebaseUser.uid)
        .get();

    if (!document.exists || document.data() == null) {
      await _firebase.signOut();
      throw Exception('بيانات المستخدم غير موجودة');
    }

    return UserModel.fromJson(document.data()!);
  }

  Future<void> logout() async {
    await _firebase.signOut();
  }
}
