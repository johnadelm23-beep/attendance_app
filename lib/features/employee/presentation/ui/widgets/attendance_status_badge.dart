import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AttendanceStatusBadge extends StatelessWidget {
  const AttendanceStatusBadge({
    super.key,
    required this.checkedIn,
    required this.checkedOut,
  });

  final bool checkedIn;
  final bool checkedOut;

  @override
  Widget build(BuildContext context) {
    final String status = !checkedIn
        ? 'لم يسجل الحضور'
        : checkedOut
        ? 'انصرف'
        : 'في العمل';

    final Color color = !checkedIn
        ? AppColors.textSecondary
        : checkedOut
        ? Colors.blue
        : Colors.green;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Text(
        status,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: color,
          fontSize: 11.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
