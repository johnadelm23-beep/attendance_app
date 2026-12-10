import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/employee/data/repo/attendance_repo.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/attendance_status_badge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeHistoryScreen extends StatefulWidget {
  const EmployeeHistoryScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<EmployeeHistoryScreen> createState() => _EmployeeHistoryScreenState();
}

class _EmployeeHistoryScreenState extends State<EmployeeHistoryScreen> {
  late Future<List<AttendanceModel>> _historyFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _historyFuture = getIt<AttendanceRepo>().getEmployeeAttendanceHistory(
      uid: widget.user.uid,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 440.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 12.h),
                  child: Text(
                    'سجل الحضور والانصراف',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<List<AttendanceModel>>(
                    future: _historyFuture,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const AppLoadingView(
                          message: 'جاري تحميل سجل الحضور...',
                        );
                      }

                      if (snapshot.hasError) {
                        return AppErrorView(
                          message: 'تعذر تحميل سجل الحضور',
                          onRetry: () => setState(_load),
                        );
                      }

                      final records = snapshot.data ?? [];
                      if (records.isEmpty) {
                        return const AppEmptyView(
                          icon: Icons.history_rounded,
                          title: 'لا يوجد سجل حضور بعد',
                          subtitle:
                              'ستظهر سجلات حضورك وانصرافك اليومية هنا بعد أول تسجيل.',
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          setState(_load);
                          await _historyFuture;
                        },
                        child: ListView.separated(
                          padding: EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 24.h),
                          itemCount: records.length,
                          separatorBuilder: (_, _) => SizedBox(height: 10.h),
                          itemBuilder: (context, index) {
                            final record = records[index];
                            return _EmployeeHistoryCard(record: record);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmployeeHistoryCard extends StatelessWidget {
  const _EmployeeHistoryCard({required this.record});

  final AttendanceModel record;

  @override
  Widget build(BuildContext context) {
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
              Expanded(
                child: Text(
                  AppDateFormatters.formatFullArabicDate(record.date),
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),
              AttendanceStatusBadge(
                checkedIn: record.checkIn != null,
                checkedOut: record.checkOut != null,
              ),
            ],
          ),
          if (record.assignedLocationName != null) ...[
            SizedBox(height: 6.h),
            Text(
              'الموقع المعيّن: ${record.assignedLocationName}',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
            ),
          ],
          SizedBox(height: 10.h),
          Row(
            children: [
              Expanded(
                child: Text(
                  'الحضور: ${record.checkIn == null ? '--:--' : AppDateFormatters.formatArabicTime(record.checkIn!)}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  'الانصراف: ${record.checkOut == null ? '--:--' : AppDateFormatters.formatArabicTime(record.checkOut!)}',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
