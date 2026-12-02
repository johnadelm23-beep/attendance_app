import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_state.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/register_screen.dart';
import 'package:attendance_app/features/auth/presentation/ui/widgets/custom_build_header.dart';
import 'package:attendance_app/features/auth/presentation/ui/widgets/custom_login_card.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_cubit.dart';
import 'package:attendance_app/features/employee/presentation/ui/screens/employee_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _login() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.backgroundColor,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 20.h),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight - 40.h,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 440.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BuildHeader(
                            textOne: "إدارة فريقك",
                            textTwo: "بكل سهولة واحترافية",
                            textThree:
                                "سجّل الدخول إلى حسابك لمتابعة وإدارة فريق العمل",
                            icon: Icons.groups_rounded,
                          ),
                          SizedBox(height: 32.h),
                          BlocConsumer<AuthCubit, AuthState>(
                            listener: (context, state) {
                              if (state is AuthFailure) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.message)),
                                );
                              } else if (state is AuthSuccess) {
                                if (state.user.role == "manager") {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('تم تسجيل الدخول بنجاح'),
                                    ),
                                  );
                                } else {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (c) => BlocProvider(
                                        create: (context) => getIt<AttendanceCubit>(),
                                        child: EmployeeHomeScreen(
                                          user: state.user,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                            builder: (context, state) {
                              return CustomLoginCard(
                                passwordController: _passwordController,
                                formKey: _formKey,
                                emailController: _emailController,
                                onLoginPressed: _login,
                                onRegisterPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => BlocProvider(
                                        create: (context) => getIt<AuthCubit>(),
                                        child: RegisterScreen(),
                                      ),
                                    ),
                                  );
                                },
                                isLoading: state is AuthLoading,
                              );
                            },
                          ),
                          SizedBox(height: 24.h),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
