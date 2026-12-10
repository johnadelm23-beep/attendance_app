import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeAssignedLocationCard extends StatelessWidget {
  const EmployeeAssignedLocationCard({super.key, required this.assignment});

  final AssignmentModel? assignment;

  @override
  Widget build(BuildContext context) {
    final current = assignment;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: AppColors.border),
      ),
      child: current == null
          ? _buildNoAssignment()
          : _buildAssignedDetails(context, current),
    );
  }

  Widget _buildNoAssignment() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Icon(
                Icons.location_off_outlined,
                color: AppColors.textSecondary,
                size: 22.sp,
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                'موقع العمل المعيّن',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        Text(
          'لم يتم تعيين موقع عمل لك بعد.',
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          'لا يمكنك تعديل موقع العمل من حسابك. تواصل مع المدير عند الحاجة.',
          style: TextStyle(
            fontSize: 12.sp,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildAssignedDetails(BuildContext context, AssignmentModel current) {
    final now = DateTime.now();
    final hasValidUrl = MapLauncherHelper.isValidLocationUrl(
      current.locationUrl,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'موقع العمل المعيّن',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
              decoration: BoxDecoration(
                color: AppColors.successBg,
                borderRadius: BorderRadius.circular(18.r),
              ),
              child: Text(
                current.statusLabelOn(now),
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  color: AppColors.success,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 14.h),
        Text(
          current.locationName,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        if (current.locationDescription.isNotEmpty) ...[
          SizedBox(height: 6.h),
          Text(
            current.locationDescription,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
        SizedBox(height: 10.h),
        Row(
          children: [
            Icon(
              Icons.date_range_outlined,
              size: 16.sp,
              color: AppColors.textSecondary,
            ),
            SizedBox(width: 6.w),
            Expanded(
              child: Text(
                '${current.scheduleTypeLabel} • من ${AppDateFormatters.formatShortDate(current.startDate)}'
                '${current.endDate == null ? ' (مستمر)' : ' إلى ${AppDateFormatters.formatShortDate(current.endDate!)}'}',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        SizedBox(
          width: double.infinity,
          height: 46.h,
          child: ElevatedButton.icon(
            onPressed: hasValidUrl
                ? () async {
                    final opened = await MapLauncherHelper.openValidatedUrl(
                      current.locationUrl,
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تعذر فتح رابط موقع العمل'),
                        ),
                      );
                    }
                  }
                : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.open_in_new_rounded, size: 18.sp),
            label: const Text('فتح موقع العمل'),
          ),
        ),
        if (!hasValidUrl) ...[
          SizedBox(height: 8.h),
          Text(
            'رابط موقع العمل غير متاح أو غير صالح حالياً.',
            style: TextStyle(fontSize: 11.sp, color: AppColors.warning),
          ),
        ],
      ],
    );
  }
}
