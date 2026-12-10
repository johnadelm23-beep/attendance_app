import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/attendance_status_badge.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TodayAttendanceRecordCard extends StatelessWidget {
  const TodayAttendanceRecordCard({super.key, required this.record});

  final AttendanceModel record;

  @override
  Widget build(BuildContext context) {
    final checkedIn = record.checkIn != null;
    final checkedOut = record.checkOut != null;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18.r,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  record.employeeName.isNotEmpty
                      ? record.employeeName[0].toUpperCase()
                      : 'م',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      record.employeeName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      record.assignedLocationName ?? 'بدون موقع عمل معيّن',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              AttendanceStatusBadge(
                checkedIn: checkedIn,
                checkedOut: checkedOut,
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Divider(height: 1, color: AppColors.border),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: _TimeMeta(
                  label: 'وقت الحضور',
                  value: record.checkIn == null
                      ? '--:--'
                      : AppDateFormatters.formatArabicTime(record.checkIn!),
                ),
              ),
              Expanded(
                child: _TimeMeta(
                  label: 'وقت الانصراف',
                  value: record.checkOut == null
                      ? '--:--'
                      : AppDateFormatters.formatArabicTime(record.checkOut!),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _GpsLocationTile(
            title: 'إحداثيات موقع الحضور الفعلي',
            missingMessage: 'موقع الحضور غير متوفر',
            buttonLabel: 'فتح موقع الحضور',
            coordinates: record.checkInLocation,
          ),
          SizedBox(height: 8.h),
          _GpsLocationTile(
            title: 'إحداثيات موقع الانصراف الفعلي',
            missingMessage: 'موقع الانصراف غير متوفر',
            buttonLabel: 'فتح موقع الانصراف',
            coordinates: record.checkOutLocation,
          ),
        ],
      ),
    );
  }
}

class _TimeMeta extends StatelessWidget {
  const _TimeMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
        ),
        SizedBox(height: 2.h),
        Text(
          value,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
        ),
      ],
    );
  }
}

class _GpsLocationTile extends StatelessWidget {
  const _GpsLocationTile({
    required this.title,
    required this.missingMessage,
    required this.buttonLabel,
    required this.coordinates,
  });

  final String title;
  final String missingMessage;
  final String buttonLabel;
  final GeoPoint? coordinates;

  @override
  Widget build(BuildContext context) {
    final point = coordinates;
    final coordText = point == null
        ? missingMessage
        : '${point.latitude.toStringAsFixed(6)}, ${point.longitude.toStringAsFixed(6)}';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(fontSize: 11.sp, color: AppColors.textSecondary),
          ),
          SizedBox(height: 4.h),
          Text(
            coordText,
            textDirection: point != null
                ? TextDirection.ltr
                : TextDirection.rtl,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w600,
              color: point != null ? AppColors.text : AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          OutlinedButton.icon(
            onPressed: point == null
                ? null
                : () async {
                    final opened = await MapLauncherHelper.openCoordinates(
                      latitude: point.latitude,
                      longitude: point.longitude,
                    );
                    if (!opened && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('تعذر فتح الموقع في تطبيق الخرائط'),
                        ),
                      );
                    }
                  },
            icon: Icon(Icons.location_searching_rounded, size: 16.sp),
            label: Text(buttonLabel),
          ),
        ],
      ),
    );
  }
}
