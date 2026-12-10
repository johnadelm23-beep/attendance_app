import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/custom_app_button.dart';
import 'package:attendance_app/core/widgets/custom_text_form_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomRegisterCard extends StatelessWidget {
  const CustomRegisterCard({
    super.key,
    required this._passwordController,
    required this._nameController,
    required this._phoneController,
    required this._emailController,
    required this._confirmPasswordController,
    required this._formKey,
    this.onRegisterPressed,
    required this.isLoading,
  });

  final TextEditingController _passwordController;
  final TextEditingController _nameController;
  final TextEditingController _phoneController;
  final bool isLoading;
  final TextEditingController _emailController;
  final TextEditingController _confirmPasswordController;
  final void Function()? onRegisterPressed;
  final GlobalKey<FormState> _formKey;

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
            _buildLabel('الاسم بالكامل'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _nameController,
              hintText: 'أدخل اسمك بالكامل',
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'من فضلك أدخل اسمك';
                }
                if (value.trim().length < 3) {
                  return 'الاسم يجب ألا يقل عن 3 أحرف';
                }
                return null;
              },
            ),
            SizedBox(height: 14.h),
            _buildLabel('رقم الهاتف'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _phoneController,
              hintText: '01xxxxxxxxx',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'من فضلك أدخل رقم الهاتف';
                }
                if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value.trim())) {
                  return 'رقم الهاتف المصري غير صحيح';
                }
                return null;
              },
            ),
            SizedBox(height: 14.h),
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
            SizedBox(height: 14.h),
            _buildLabel('كلمة المرور'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _passwordController,
              hintText: 'أدخل كلمة المرور',
              prefixIcon: Icons.lock_outline_rounded,
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'من فضلك أدخل كلمة المرور';
                }
                if (value.length < 6) {
                  return 'كلمة المرور يجب ألا تقل عن 6 أحرف';
                }
                return null;
              },
            ),
            SizedBox(height: 14.h),
            _buildLabel('تأكيد كلمة المرور'),
            SizedBox(height: 8.h),
            CustomTextFormField(
              controller: _confirmPasswordController,
              hintText: 'أعد إدخال كلمة المرور',
              prefixIcon: Icons.lock_reset_rounded,
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'من فضلك أكد كلمة المرور';
                }
                if (value != _passwordController.text) {
                  return 'كلمتا المرور غير متطابقتين';
                }
                return null;
              },
            ),
            SizedBox(height: 22.h),
            CustomAppButton(
              text: 'إنشاء حساب',
              isLoading: isLoading,
              onPressed: onRegisterPressed,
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
