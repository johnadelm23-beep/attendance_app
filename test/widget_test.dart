import 'package:attendance_app/app.dart';
import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/auth/data/repo/auth_repo.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

class _SmokeFakeAuthRepo implements AuthRepo {
  @override
  Future<UserModel?> getCurrentUserProfile() async => null;

  @override
  Future<UserModel> login({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<UserModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }
}

void main() {
  testWidgets('App renders LoginScreen inside ScreenUtilInit', (tester) async {
    await getIt.reset();
    getIt.registerFactory<AuthCubit>(() => AuthCubit(_SmokeFakeAuthRepo()));

    await tester.pumpWidget(
      App(
        home: BlocProvider(
          create: (_) => getIt<AuthCubit>(),
          child: const LoginScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MaterialApp), findsOneWidget);
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsAtLeastNWidgets(1));
  });
}
