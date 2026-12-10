import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/custom_app_button.dart';
import 'package:attendance_app/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomLoginCard extends StatelessWidget {
  const CustomLoginCard({
    super.key,
    required this._passwordController,
    required this._formKey,
    required this._emailController,
    required this.onLoginPressed,
    required this.onRegisterPressed,
    required this.isLoading,
  });

  final TextEditingController _passwordController;
  final bool isLoading;
  final GlobalKey<FormState> _formKey;
  final TextEditingController _emailController;
  final VoidCallback onLoginPressed;
  final VoidCallback onRegisterPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(22.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'تسجيل الدخول',
              style: TextStyle(
                fontSize: 20.sp,
                fontFamily: 'AppFont',
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            SizedBox(height: 6.h),
            Text(
              'أدخل بيانات حسابك للمتابعة',
              style: TextStyle(
                fontSize: 13.sp,
                fontFamily: 'AppFont',
                color: AppColors.textSecondary,
              ),
            ),
            SizedBox(height: 22.h),
            _buildLabel('البريد الإلكتروني'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _emailController,
              hintText: 'example@email.com',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'من فضلك أدخل البريد الإلكتروني';
                }
                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(value.trim())) {
                  return 'البريد الإلكتروني غير صحيح';
                }
                return null;
              },
            ),
            SizedBox(height: 16.h),
            _buildLabel('كلمة المرور'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _passwordController,
              hintText: 'أدخل كلمة المرور',
              prefixIcon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'من فضلك أدخل كلمة المرور';
                }
                return null;
              },
            ),
            SizedBox(height: 24.h),
            CustomAppButton(
              text: 'تسجيل الدخول',
              isLoading: isLoading,
              onPressed: onLoginPressed,
            ),
            SizedBox(height: 12.h),
            CustomAppButton(
              text: 'إنشاء حساب موظف جديد',
              isOutlined: true,
              onPressed: isLoading ? null : onRegisterPressed,
            ),
          ],
        ),
      ),
    );
  }
}

Widget _buildLabel(String title) {
  return Text(
    title,
    style: TextStyle(
      fontSize: 13.sp,
      fontFamily: 'AppFont',
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    ),
  );
}
