
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeHomeHeader extends StatelessWidget {
  const EmployeeHomeHeader({
    super.key,
    required this.user,
    required this.date,
  });

  final UserModel user;
  final String date;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'أهلاً، ${user.name}',
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
              SizedBox(height: 6.h),
              Text(
                date,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        CircleAvatar(
          radius: 23.r,
          backgroundColor: AppColors.primaryLight,
          child: Text(
            user.name.isNotEmpty ? user.name[0].toUpperCase() : 'م',
            style: TextStyle(
              fontSize: 19.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
