import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class BuildHeader extends StatelessWidget {
  const BuildHeader({
    super.key,
    required this.textOne,
    required this.textTwo,
    this.textThree,
    this.icon,
  });

  final String textOne;
  final String textTwo;
  final String? textThree;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 52.w,
          height: 52.w,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14.r),
          ),
          padding: EdgeInsets.all(8.w),
          child: Image.asset(
            'assets/branding/splash_logo.png',
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => Icon(
              icon ?? Icons.verified_user_outlined,
              color: Colors.white,
              size: 26.sp,
            ),
          ),
        ),
        SizedBox(height: 18.h),
        Text(
          textOne,
          style: TextStyle(
            fontSize: 28.sp,
            fontFamily: 'AppFont',
            fontWeight: FontWeight.bold,
            color: AppColors.text,
            height: 1.3,
          ),
        ),
        Text(
          textTwo,
          style: TextStyle(
            fontSize: 22.sp,
            fontFamily: 'AppFont',
            fontWeight: FontWeight.bold,
            color: AppColors.accent,
            height: 1.35,
          ),
        ),
        if (textThree != null && textThree!.isNotEmpty) ...[
          SizedBox(height: 8.h),
          Text(
            textThree!,
            style: TextStyle(
              fontSize: 13.sp,
              fontFamily: 'AppFont',
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ],
    );
  }
}
