import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_card.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_cubit.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/assign_employee_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/widgets/today_attendance_record_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeDetailsScreen extends StatefulWidget {
  const EmployeeDetailsScreen({
    super.key,
    required this.manager,
    required this.employee,
  });

  final UserModel manager;
  final UserModel employee;

  @override
  State<EmployeeDetailsScreen> createState() => _EmployeeDetailsScreenState();
}

class _EmployeeDetailsScreenState extends State<EmployeeDetailsScreen> {
  late Future<EmployeeDetailsData> _detailsFuture;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  void _loadDetails() {
    _detailsFuture = getIt<ManagerRepo>().fetchEmployeeDetails(widget.employee);
  }

  Future<void> _openAssignScreen({AssignmentModel? editingAssignment}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) =>
              getIt<AssignmentsCubit>()
                ..loadInitialData(selectedEmployeeId: widget.employee.uid),
          child: AssignEmployeeScreen(
            manager: widget.manager,
            preselectedEmployee: widget.employee,
            editingAssignment: editingAssignment,
          ),
        ),
      ),
    );
    if (mounted) {
      setState(() {
        _loadDetails();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.manager.isManager) {
      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: AppErrorView(
            message: 'غير مصرح لك بالوصول إلى بيانات الموظفين.',
          ),
        ),
      );
    }

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(widget.employee.name),
          backgroundColor: AppColors.surface,
          foregroundColor: AppColors.text,
          elevation: 0,
        ),
        body: FutureBuilder<EmployeeDetailsData>(
          future: _detailsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const AppLoadingView(
                message: 'جاري تحميل تفاصيل الموظف...',
              );
            }

            if (snapshot.hasError) {
              return AppErrorView(
                message: 'تعذر تحميل تفاصيل الموظف',
                onRetry: () {
                  setState(() {
                    _loadDetails();
                  });
                },
              );
            }

            final data = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async {
                setState(() {
                  _loadDetails();
                });
                await _detailsFuture;
              },
              child: ListView(
                padding: EdgeInsets.all(16.w),
                children: [
                  EmployeeCard(
                    name: data.employee.name,
                    email: data.employee.email,
                    phone: data.employee.phone,
                  ),
                  SizedBox(height: 16.h),
                  _buildCurrentAssignmentCard(data.activeAssignment),
                  SizedBox(height: 16.h),
                  Text(
                    'حضور اليوم',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (data.todayAttendance == null)
                    const AppEmptyView(
                      icon: Icons.access_time_rounded,
                      title: 'لم يسجل الحضور اليوم',
                      subtitle:
                          'لا يوجد سجل حضور لهذا الموظف حتى الآن في تاريخ اليوم.',
                    )
                  else
                    TodayAttendanceRecordCard(record: data.todayAttendance!),
                  SizedBox(height: 18.h),
                  Text(
                    'سجل التعيينات (${data.assignmentHistory.length})',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  if (data.assignmentHistory.isEmpty)
                    const AppEmptyView(
                      icon: Icons.history_rounded,
                      title: 'لا يوجد سجل تعيينات',
                      subtitle: 'لم يتم تعيين أي موقع عمل لهذا الموظف سابقاً.',
                    )
                  else
                    ...data.assignmentHistory.map(
                      (assignment) => Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _AssignmentHistoryTile(
                          assignment: assignment,
                          onEdit: () =>
                              _openAssignScreen(editingAssignment: assignment),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentAssignmentCard(AssignmentModel? activeAssignment) {
    final hasValidUrl = MapLauncherHelper.isValidLocationUrl(
      activeAssignment?.locationUrl,
    );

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
          Row(
            children: [
              Expanded(
                child: Text(
                  'موقع العمل المعيّن اليوم',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () =>
                    _openAssignScreen(editingAssignment: activeAssignment),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                icon: Icon(Icons.edit_location_alt_outlined, size: 16.sp),
                label: Text(
                  activeAssignment == null ? 'تعيين موقع' : 'تعديل التعيين',
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          if (activeAssignment == null)
            Text(
              'لا يوجد موقع عمل نشط لهذا الموظف اليوم.',
              style: TextStyle(fontSize: 13.sp, color: AppColors.textSecondary),
            )
          else ...[
            Text(
              activeAssignment.locationName,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
            if (activeAssignment.locationDescription.isNotEmpty) ...[
              SizedBox(height: 4.h),
              Text(
                activeAssignment.locationDescription,
                style: TextStyle(
                  fontSize: 13.sp,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            SizedBox(height: 8.h),
            Text(
              '${activeAssignment.scheduleTypeLabel} • من ${AppDateFormatters.formatShortDate(activeAssignment.startDate)}'
              '${activeAssignment.endDate == null ? ' (مستمر)' : ' إلى ${AppDateFormatters.formatShortDate(activeAssignment.endDate!)}'}',
              style: TextStyle(fontSize: 12.sp, color: AppColors.textSecondary),
            ),
            SizedBox(height: 10.h),
            OutlinedButton.icon(
              onPressed: hasValidUrl
                  ? () async {
                      final opened = await MapLauncherHelper.openValidatedUrl(
                        activeAssignment.locationUrl,
                      );
                      if (!opened && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('تعذر فتح رابط موقع العمل'),
                          ),
                        );
                      }
                    }
                  : null,
              icon: Icon(Icons.open_in_new_rounded, size: 16.sp),
              label: const Text('فتح موقع العمل'),
            ),
          ],
        ],
      ),
    );
  }
}

class _AssignmentHistoryTile extends StatelessWidget {
  const _AssignmentHistoryTile({
    required this.assignment,
    required this.onEdit,
  });

  final AssignmentModel assignment;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = assignment.statusOn(now);
    final Color statusColor;
    switch (status) {
      case AssignmentEffectiveStatus.activeNow:
        statusColor = AppColors.success;
        break;
      case AssignmentEffectiveStatus.upcoming:
        statusColor = AppColors.primary;
        break;
      case AssignmentEffectiveStatus.expired:
      case AssignmentEffectiveStatus.inactive:
        statusColor = AppColors.textSecondary;
        break;
    }

    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  assignment.locationName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${assignment.scheduleTypeLabel} • ${AppDateFormatters.formatShortDate(assignment.startDate)}'
                  '${assignment.endDate == null ? ' - مستمر' : ' إلى ${AppDateFormatters.formatShortDate(assignment.endDate!)}'}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  assignment.statusLabelOn(now),
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ),
              if (assignment.isActive)
                TextButton(onPressed: onEdit, child: const Text('تعديل')),
            ],
          ),
        ],
      ),
    );
  }
}
