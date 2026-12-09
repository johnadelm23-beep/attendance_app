import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/navigation/role_router.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_state.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Root authentication gate that checks FirebaseAuth + Firestore profile on
/// app startup and preserves authenticated sessions across restarts.
class AuthGateScreen extends StatelessWidget {
  const AuthGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AuthCubit>()..checkAuthStatus(),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is AuthSuccess) {
            return RoleRouter.buildHomeForUser(state.user);
          }

          if (state is AuthUnauthenticated || state is AuthLogoutSuccess) {
            return const LoginScreen();
          }

          if (state is AuthFailure) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                backgroundColor: AppColors.background,
                body: SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppErrorView(
                            message: state.message,
                            onRetry: () =>
                                context.read<AuthCubit>().checkAuthStatus(),
                          ),
                          SizedBox(height: 8.h),
                          TextButton(
                            onPressed: () =>
                                RoleRouter.navigateToLogin(context),
                            child: const Text('العودة إلى تسجيل الدخول'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          return const Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: AppLoadingView(message: 'جاري التحقق من الجلسة...'),
            ),
          );
        },
      ),
    );
  }
}

