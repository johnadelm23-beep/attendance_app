
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/custom_app_button.dart';
import 'package:attendance_app/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomLoginCard extends StatelessWidget {
  const CustomLoginCard({
    super.key,
    required TextEditingController passwordController,
    required GlobalKey<FormState> formKey,
    required TextEditingController emailController,
    required this.onLoginPressed,
    required this.onRegisterPressed, required this.isLoading,
  }) : _passwordController = passwordController,
       _formKey = formKey,
       _emailController = emailController;

  final TextEditingController _passwordController;
  final bool isLoading;
  final GlobalKey<FormState> _formKey;
  final TextEditingController _emailController;
  final VoidCallback onLoginPressed;
  final VoidCallback onRegisterPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: const Color(0xffEAECF0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xff101828).withValues(alpha: 0.04),
            blurRadius: 24.r,
            offset: Offset(0, 8.h),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "تسجيل الدخول",
              style: TextStyle(
                fontSize: 22.sp,
                fontFamily: "AppFont",
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              "أدخل بيانات حسابك للمتابعة",
              style: TextStyle(
                fontSize: 13.sp,
                fontFamily: "AppFont",
                color: AppColors.secondaryTextColor,
              ),
            ),
            SizedBox(height: 28.h),
            _buildLabel("البريد الإلكتروني"),
            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _emailController,
              hintText: "example@email.com",
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "من فضلك أدخل البريد الإلكتروني";
                }
                return null;
              },
            ),
            SizedBox(height: 22.h),
            _buildLabel("كلمة المرور"),
            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _passwordController,
              hintText: "أدخل كلمة المرور",
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "من فضلك أدخل كلمة المرور";
                }
                return null;
              },
            ),
            SizedBox(height: 28.h),
            CustomAppButton(
              text: "تسجيل الدخول",
            
              onPressed:isLoading?null: onLoginPressed,
            ),
            SizedBox(height: 12.h),
            CustomAppButton(
             
              text: "إنشاء حساب جديد",
              onPressed:isLoading?null: onRegisterPressed,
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
      fontSize: 14.sp,
      fontFamily: "AppFont",
      fontWeight: FontWeight.bold,
      color: AppColors.textColor,
    ),
  );
}
