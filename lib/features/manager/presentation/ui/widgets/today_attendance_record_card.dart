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
                  label: 'الحضور',
                  value: record.checkIn == null
                      ? '--:--'
                      : AppDateFormatters.formatArabicTime(record.checkIn!),
                ),
              ),
              Expanded(
                child: _TimeMeta(
                  label: 'الانصراف',
                  value: record.checkOut == null
                      ? '--:--'
                      : AppDateFormatters.formatArabicTime(record.checkOut!),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          _LocationComparisonRow(
            label: 'موقع التعيين',
            coordinates: record.assignedLocationCoordinates,
            subtitle: record.assignedLocationName,
          ),
          if (record.checkInLocation != null) ...[
            SizedBox(height: 6.h),
            _LocationComparisonRow(
              label: 'إحداثيات الحضور الفعلية',
              coordinates: record.checkInLocation,
              distanceMeters: record.checkInDistanceMeters,
              allowedRadiusMeters: record.allowedRadiusMeters,
              isWithinRadius: record.isWithinCheckInRadius,
            ),
          ],
          if (record.checkOutLocation != null) ...[
            SizedBox(height: 6.h),
            _LocationComparisonRow(
              label: 'إحداثيات الانصراف الفعلية',
              coordinates: record.checkOutLocation,
              distanceMeters: record.checkOutDistanceMeters,
              allowedRadiusMeters: record.allowedRadiusMeters,
              isWithinRadius: record.isWithinCheckOutRadius,
            ),
          ],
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

class _LocationComparisonRow extends StatelessWidget {
  const _LocationComparisonRow({
    required this.label,
    required this.coordinates,
    this.subtitle,
    this.distanceMeters,
    this.allowedRadiusMeters,
    this.isWithinRadius,
  });

  final String label;
  final GeoPoint? coordinates;
  final String? subtitle;
  final double? distanceMeters;
  final double? allowedRadiusMeters;
  final bool? isWithinRadius;

  @override
  Widget build(BuildContext context) {
    final coordText = coordinates == null
        ? (subtitle ?? 'غير متوفر')
        : '${coordinates!.latitude.toStringAsFixed(5)}, ${coordinates!.longitude.toStringAsFixed(5)}';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  coordText,
                  textDirection: coordinates != null
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
                if (distanceMeters != null) ...[
                  SizedBox(height: 3.h),
                  Text(
                    'المسافة عن الموقع المعيّن: ${AppDateFormatters.formatDistanceMeters(distanceMeters)}'
                    '${allowedRadiusMeters != null ? ' (النطاق ${allowedRadiusMeters!.round()} م)' : ''}',
                    style: TextStyle(
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                      color: isWithinRadius == true
                          ? AppColors.success
                          : AppColors.warning,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (coordinates != null)
            IconButton(
              tooltip: 'فتح في الخرائط',
              onPressed: () {
                MapLauncherHelper.openLocation(
                  latitude: coordinates!.latitude,
                  longitude: coordinates!.longitude,
                );
              },
              icon: Icon(
                Icons.open_in_new_rounded,
                size: 18.sp,
                color: AppColors.primary,
              ),
            ),
        ],
      ),
    );
  }
}
