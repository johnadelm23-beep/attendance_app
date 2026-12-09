import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_state.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/assign_employee_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/widgets/manager_stat_card.dart';
import 'package:attendance_app/features/manager/presentation/ui/widgets/today_attendance_record_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ManagerDashboardScreen extends StatelessWidget {
  const ManagerDashboardScreen({super.key, required this.manager});

  final UserModel manager;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<ManagerDashboardCubit, ManagerDashboardState>(
          builder: (context, state) {
            if (state is ManagerDashboardLoading ||
                state is ManagerDashboardInitial) {
              return const AppLoadingView(
                message: 'جاري تحميل إحصائيات اليوم...',
              );
            }

            if (state is ManagerDashboardFailure) {
              return AppErrorView(
                message: state.message,
                onRetry: () =>
                    context.read<ManagerDashboardCubit>().loadDashboard(),
              );
            }

            final data = (state as ManagerDashboardLoaded).data;
            return RefreshIndicator(
              onRefresh: () =>
                  context.read<ManagerDashboardCubit>().loadDashboard(),
              child: ListView(
                padding: EdgeInsets.fromLTRB(16.w, 20.h, 16.w, 24.h),
                children: [
                  _buildHeader(context),
                  SizedBox(height: 18.h),
                  _buildStatsGrid(data),
                  SizedBox(height: 20.h),
                  _buildAssignedLocationsSection(data),
                  SizedBox(height: 20.h),
                  _buildTodayAttendancesSection(data),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لوحة تحكم المدير',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  'أهلاً ${manager.name} • ${AppDateFormatters.formatFullArabicDate(DateTime.now())}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => getIt<AssignmentsCubit>()..loadInitialData(),
                    child: AssignEmployeeScreen(manager: manager),
                  ),
                ),
              );
              if (context.mounted) {
                context.read<ManagerDashboardCubit>().loadDashboard();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.assignment_ind_outlined, size: 18.sp),
            label: Text('تعيين موقع', style: TextStyle(fontSize: 12.sp)),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(ManagerDashboardData data) {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12.h,
      crossAxisSpacing: 12.w,
      childAspectRatio: 1.45,
      children: [
        ManagerStatCard(
          title: 'إجمالي الموظفين',
          value: data.totalEmployees,
          icon: Icons.groups_rounded,
          accentColor: AppColors.primary,
          iconBackground: AppColors.primaryLight,
        ),
        ManagerStatCard(
          title: 'سجلوا الحضور اليوم',
          value: data.checkedInToday,
          icon: Icons.how_to_reg_rounded,
          accentColor: AppColors.success,
          iconBackground: AppColors.successBg,
        ),
        ManagerStatCard(
          title: 'في العمل حالياً',
          value: data.currentlyWorkingCount,
          icon: Icons.work_history_rounded,
          accentColor: AppColors.primary,
          iconBackground: AppColors.primaryLight,
        ),
        ManagerStatCard(
          title: 'لم يسجلوا الحضور',
          value: data.notCheckedInCount,
          icon: Icons.person_off_outlined,
          accentColor: AppColors.warning,
          iconBackground: AppColors.warningBg,
        ),
        ManagerStatCard(
          title: 'سجلوا الانصراف',
          value: data.checkedOutCount,
          icon: Icons.logout_rounded,
          accentColor: const Color(0xFF2E90FA),
          iconBackground: const Color(0xFFEFF8FF),
        ),
        ManagerStatCard(
          title: 'مواقع العمل المسجلة',
          value: data.workLocations.length,
          icon: Icons.location_city_rounded,
          accentColor: AppColors.leave,
          iconBackground: AppColors.leaveBg,
        ),
      ],
    );
  }

  Widget _buildAssignedLocationsSection(ManagerDashboardData data) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'توزيع مواقع العمل اليوم',
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          SizedBox(height: 12.h),
          if (data.employeeItems.isEmpty)
            Text(
              'لا يوجد موظفون مسجلون حتى الآن.',
              style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
            )
          else
            ...data.employeeItems.map((item) {
              final assignment = item.activeAssignment;
              return Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: Row(
                  children: [
                    Icon(
                      assignment != null
                          ? Icons.location_on_outlined
                          : Icons.location_off_outlined,
                      size: 18.sp,
                      color: assignment != null
                          ? AppColors.primary
                          : AppColors.textHint,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        item.employee.name,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: assignment != null
                            ? AppColors.primaryLight
                            : AppColors.background,
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      child: Text(
                        assignment?.locationName ?? 'غير معيّن',
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                          color: assignment != null
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildTodayAttendancesSection(ManagerDashboardData data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'سجلات الحضور اليوم (${data.todayAttendances.length})',
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        SizedBox(height: 12.h),
        if (data.todayAttendances.isEmpty)
          const AppEmptyView(
            icon: Icons.fact_check_outlined,
            title: 'لا توجد سجلات حضور اليوم',
            subtitle: 'ستظهر سجلات الحضور والانصراف هنا فور تسجيل الموظفين.',
          )
        else
          ...data.todayAttendances.map(
            (record) => Padding(
              padding: EdgeInsets.only(bottom: 12.h),
              child: TodayAttendanceRecordCard(record: record),
            ),
          ),
      ],
    );
  }
}
