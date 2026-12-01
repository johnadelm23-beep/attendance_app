import 'package:attendance_app/features/auth/data/repo/auth_repo.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _authRepo;

  AuthCubit(this._authRepo) : super(AuthInitial());

  Future<void> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    emit(AuthLoading());

    try {
      final response =  await _authRepo.register(
        name: name,
        phone: phone,
        email: email,
        password: password,
      );

      emit(AuthSuccess(response));
    } on FirebaseAuthException catch (e) {
      emit(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      emit(const AuthFailure('حدث خطأ، حاول مرة أخرى'));
    }
  }

  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    try {
    final user=  await _authRepo.login(email: email, password: password);

      emit(AuthSuccess(user));
    } on FirebaseAuthException catch (e) {
      emit(AuthFailure(_getAuthErrorMessage(e.code)));
    } catch (e) {
      emit(const AuthFailure('حدث خطأ، حاول مرة أخرى'));
    }
  }

  Future<void> logout() async {
    emit(AuthLoading());

    try {
      await _authRepo.logout();
      emit(AuthLogoutSuccess());
    } catch (e) {
      emit(const AuthFailure('فشل تسجيل الخروج'));
    }
  }

  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';

      case 'invalid-email':
        return 'البريد الإلكتروني غير صحيح';

      case 'weak-password':
        return 'كلمة المرور ضعيفة';

      case 'user-not-found':
        return 'الحساب غير موجود';

      case 'wrong-password':
      case 'invalid-credential':
        return 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

      case 'network-request-failed':
        return 'تحقق من اتصال الإنترنت';

      case 'too-many-requests':
        return 'محاولات كثيرة، حاول مرة أخرى لاحقاً';

      default:
        return 'حدث خطأ، حاول مرة أخرى';
    }
  }
}
