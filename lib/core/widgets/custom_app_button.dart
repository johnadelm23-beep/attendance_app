import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomAppButton extends StatelessWidget {
  const CustomAppButton({super.key, required this.text, this.onPressed,});
  final String text;
  // final bool isLoading;
  final void Function()? onPressed;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14.r),
        ),
        minimumSize: Size(double.infinity, 60),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17.sp,
          fontFamily: "AppFont",
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
