import 'package:attendance_app/core/theme/app_colors.dart';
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
          // spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Text(
            //   "إنشاء حساب",
            //   style: TextStyle(
            //     fontSize: 22.sp,
            //     fontFamily: "AppFont",
            //     fontWeight: FontWeight.bold,
            //     color: AppColors.textColor,
            //   ),
            // ),
            // SizedBox(height: 8.h),
            // Text(
            //   "املأ البيانات التالية لإنشاء حسابك",
            //   style: TextStyle(
            //     fontSize: 13.sp,
            //     fontFamily: "AppFont",
            //     color: AppColors.secondaryTextColor,
            //   ),
            // ),
            // SizedBox(height: 24.h),
            _buildLabel("الاسم بالكامل"),
            // SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _nameController,
              hintText: "أدخل اسمك بالكامل",
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "من فضلك أدخل اسمك";
                }

                if (value.trim().length < 3) {
                  return "الاسم يجب ألا يقل عن 3 أحرف";
                }

                return null;
              },
            ),

            SizedBox(height: 10.h),
            _buildLabel("رقم الهاتف"),
            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _phoneController,
              hintText: "01xxxxxxxxx",
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return "من فضلك أدخل رقم الهاتف";
                }

                if (!RegExp(r'^01[0125][0-9]{8}$').hasMatch(value.trim())) {
                  return "رقم الهاتف المصري غير صحيح";
                }

                return null;
              },
            ),

            SizedBox(height: 10.h),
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

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(value.trim())) {
                  return "البريد الإلكتروني غير صحيح";
                }

                return null;
              },
            ),

            SizedBox(height: 10.h),
            _buildLabel("كلمة المرور"),
            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _passwordController,
              hintText: "أدخل كلمة المرور",
              isPassword: true,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "من فضلك أدخل كلمة المرور";
                }

                if (value.length < 6) {
                  return "كلمة المرور يجب ألا تقل عن 6 أحرف";
                }

                return null;
              },
            ),

            SizedBox(height: 18.h),

            _buildLabel("تأكيد كلمة المرور"),
            SizedBox(height: 10.h),
            CustomTextFormField(
              controller: _confirmPasswordController,
              hintText: "أعد إدخال كلمة المرور",
              isPassword: true,
              textInputAction: TextInputAction.done,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return "من فضلك أكد كلمة المرور";
                }

                if (value != _passwordController.text) {
                  return "كلمتا المرور غير متطابقتين";
                }

                return null;
              },
            ),

            SizedBox(height: 20.h),

            SizedBox(
              height: 56.h,
              child: ElevatedButton(
                onPressed: isLoading ? null : onRegisterPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                ),
                child: Text(
                  "إنشاء حساب",
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontFamily: "AppFont",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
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
