import 'package:attendance_app/core/navigation/role_router.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_state.dart';
import 'package:attendance_app/features/auth/presentation/ui/widgets/custom_build_header.dart';
import 'package:attendance_app/features/auth/presentation/ui/widgets/custom_register_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _register() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthCubit>().register(
        name: _nameController.text,
        phone: _phoneController.text,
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
                    minHeight: (constraints.maxHeight - 40.h).clamp(
                      0.0,
                      double.infinity,
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 440.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const BuildHeader(
                            textOne: 'انضم إلى فريقنا',
                            textTwo: 'أنشئ حسابك الآن',
                            textThree:
                                'أدخل بياناتك لإنشاء حساب الموظف والبدء في استخدام النظام',
                          ),
                          SizedBox(height: 32.h),
                          BlocConsumer<AuthCubit, AuthState>(
                            listener: (context, state) {
                              if (state is AuthFailure) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(state.message)),
                                );
                              } else if (state is AuthSuccess) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تم إنشاء حسابك بنجاح'),
                                  ),
                                );
                                RoleRouter.navigateToRoleHome(
                                  context,
                                  state.user,
                                );
                              }
                            },
                            builder: (context, state) {
                              return CustomRegisterCard(
                                passwordController: _passwordController,
                                nameController: _nameController,
                                phoneController: _phoneController,
                                emailController: _emailController,
                                confirmPasswordController:
                                    _confirmPasswordController,
                                formKey: _formKey,
                                onRegisterPressed: _register,
                                isLoading: state is AuthLoading,
                              );
                            },
                          ),
                          SizedBox(height: 16.h),
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('لديك حساب بالفعل؟ تسجيل الدخول'),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            'نظام إدارة الحضور والانصراف',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: 'AppFont',
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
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
