import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/attendance_time_row.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/attendance_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeAttendanceCard extends StatelessWidget {
  const EmployeeAttendanceCard({
    super.key,
    required this.checkedIn,
    required this.checkedOut,
    required this.checkInTime,
    required this.checkOutTime,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.isLoading,
  });

  final bool checkedIn;
  final bool checkedOut;
  final String checkInTime;
  final String checkOutTime;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'تسجيل الحضور والانصراف',
                  style: TextStyle(
                    fontSize: 17.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.w),
              AttendanceStatusBadge(
                checkedIn: checkedIn,
                checkedOut: checkedOut,
              ),
            ],
          ),
          SizedBox(height: 22.h),
          AttendanceTimeRow(
            title: 'وقت الحضور',
            time: checkInTime,
            icon: Icons.login_rounded,
          ),
          SizedBox(height: 14.h),
          AttendanceTimeRow(
            title: 'وقت الانصراف',
            time: checkOutTime,
            icon: Icons.logout_rounded,
          ),
          SizedBox(height: 24.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton(
              onPressed: isLoading || checkedIn ? null : onCheckIn,
              child: isLoading
                  ? SizedBox(
                      width: 20.w,
                      height: 20.w,
                      child: const CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('تسجيل الحضور'),
            ),
          ),
          SizedBox(height: 12.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: OutlinedButton(
              onPressed: isLoading || !checkedIn || checkedOut
                  ? null
                  : onCheckOut,
              child: const Text('تسجيل الانصراف'),
            ),
          ),
        ],
      ),
    );
  }
}
