import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Clean coordinate preview widget when Google Maps SDK API key is not
/// configured in native platform manifests. Provides coordinate display and
/// one-tap launch into an external maps application.
class LocationCoordinatePreview extends StatelessWidget {
  const LocationCoordinatePreview({
    super.key,
    required this.latitude,
    required this.longitude,
    this.locationName,
    this.allowedRadiusMeters,
    this.showExternalMapButton = true,
    this.showDirectionsButton = false,
  });

  final double latitude;
  final double longitude;
  final String? locationName;
  final double? allowedRadiusMeters;
  final bool showExternalMapButton;
  final bool showDirectionsButton;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(13.r)),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: 112.h),
              child: CustomPaint(
                painter: _MapGridPainter(),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 14.h,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.location_on_rounded,
                            color: AppColors.primary,
                            size: 26.sp,
                          ),
                        ),
                        if (locationName != null &&
                            locationName!.isNotEmpty) ...[
                          SizedBox(height: 6.h),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 4.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20.r),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(
                              locationName!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.my_location_rounded,
                      size: 16.sp,
                      color: AppColors.textSecondary,
                    ),
                    SizedBox(width: 6.w),
                    Expanded(
                      child: Text(
                        '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}',
                        textDirection: TextDirection.ltr,
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    if (allowedRadiusMeters != null)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 3.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Text(
                          'نطاق ${allowedRadiusMeters!.round()} م',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                if (showExternalMapButton || showDirectionsButton) ...[
                  SizedBox(height: 10.h),
                  Row(
                    children: [
                      if (showExternalMapButton)
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final opened =
                                  await MapLauncherHelper.openLocation(
                                    latitude: latitude,
                                    longitude: longitude,
                                  );
                              if (!opened && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تعذر فتح تطبيق الخرائط'),
                                  ),
                                );
                              }
                            },
                            icon: Icon(Icons.map_outlined, size: 18.sp),
                            label: const Text('عرض على الخريطة'),
                          ),
                        ),
                      if (showExternalMapButton && showDirectionsButton)
                        SizedBox(width: 8.w),
                      if (showDirectionsButton)
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final opened =
                                  await MapLauncherHelper.openDirections(
                                    latitude: latitude,
                                    longitude: longitude,
                                  );
                              if (!opened && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('تعذر فتح اتجاهات الخريطة'),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                            icon: Icon(Icons.directions_rounded, size: 18.sp),
                            label: const Text('الاتجاهات'),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFFEEF3F6);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final gridPaint = Paint()
      ..color = AppColors.border
      ..strokeWidth = 1;

    const step = 24.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final roadPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(0, size.height * 0.65),
      Offset(size.width, size.height * 0.32),
      roadPaint,
    );
    canvas.drawLine(
      Offset(size.width * 0.35, 0),
      Offset(size.width * 0.58, size.height),
      roadPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
