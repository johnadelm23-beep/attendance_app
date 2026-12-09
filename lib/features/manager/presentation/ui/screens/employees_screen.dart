import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/attendance_status_badge.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_state.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/assign_employee_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/employee_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key, required this.manager});

  final UserModel manager;

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<ManagerDashboardCubit, ManagerDashboardState>(
          builder: (context, state) {
            if (state is ManagerDashboardLoading ||
                state is ManagerDashboardInitial) {
              return const AppLoadingView(message: 'جاري تحميل الموظفين...');
            }

            if (state is ManagerDashboardFailure) {
              return AppErrorView(
                message: state.message,
                onRetry: () =>
                    context.read<ManagerDashboardCubit>().loadDashboard(),
              );
            }

            final data = (state as ManagerDashboardLoaded).data;
            final filtered = _filterEmployees(data.employeeItems);

            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 18.h, 16.w, 12.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الموظفون (${data.employeeItems.length})',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      SizedBox(height: 12.h),
                      TextField(
                        controller: _searchController,
                        onChanged: (value) {
                          setState(() {
                            _query = value.trim().toLowerCase();
                          });
                        },
                        decoration: InputDecoration(
                          hintText: 'ابحث بالاسم أو رقم الهاتف...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _query = '';
                                    });
                                  },
                                  icon: const Icon(Icons.close_rounded),
                                )
                              : null,
                          filled: true,
                          fillColor: AppColors.surface,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14.r),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14.r),
                            borderSide: const BorderSide(
                              color: AppColors.border,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: filtered.isEmpty
                      ? AppEmptyView(
                          icon: Icons.people_outline_rounded,
                          title: _query.isEmpty
                              ? 'لا يوجد موظفون مسجلون'
                              : 'لا توجد نتائج مطابقة',
                          subtitle: _query.isEmpty
                              ? 'سيظهر الموظفون هنا فور إنشاء حساباتهم.'
                              : 'جرّب البحث باسم آخر أو رقم هاتف مختلف.',
                        )
                      : RefreshIndicator(
                          onRefresh: () => context
                              .read<ManagerDashboardCubit>()
                              .loadDashboard(),
                          child: ListView.separated(
                            padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 24.h),
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) => SizedBox(height: 10.h),
                            itemBuilder: (context, index) {
                              final item = filtered[index];
                              return _EmployeeListTile(
                                item: item,
                                onOpenDetails: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => EmployeeDetailsScreen(
                                        manager: widget.manager,
                                        employee: item.employee,
                                      ),
                                    ),
                                  );
                                  if (context.mounted) {
                                    context
                                        .read<ManagerDashboardCubit>()
                                        .loadDashboard();
                                  }
                                },
                                onAssign: () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => BlocProvider(
                                        create: (_) => getIt<AssignmentsCubit>()
                                          ..loadInitialData(
                                            selectedEmployeeId:
                                                item.employee.uid,
                                          ),
                                        child: AssignEmployeeScreen(
                                          manager: widget.manager,
                                          preselectedEmployee: item.employee,
                                        ),
                                      ),
                                    ),
                                  );
                                  if (context.mounted) {
                                    context
                                        .read<ManagerDashboardCubit>()
                                        .loadDashboard();
                                  }
                                },
                              );
                            },
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  List<EmployeeOverviewItem> _filterEmployees(
    List<EmployeeOverviewItem> items,
  ) {
    if (_query.isEmpty) return items;
    return items.where((item) {
      final name = item.employee.name.toLowerCase();
      final phone = item.employee.phone.toLowerCase();
      return name.contains(_query) || phone.contains(_query);
    }).toList();
  }
}

class _EmployeeListTile extends StatelessWidget {
  const _EmployeeListTile({
    required this.item,
    required this.onOpenDetails,
    required this.onAssign,
  });

  final EmployeeOverviewItem item;
  final VoidCallback onOpenDetails;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    final checkedIn = item.todayAttendance?.checkIn != null;
    final checkedOut = item.todayAttendance?.checkOut != null;

    return InkWell(
      onTap: onOpenDetails,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(14.w),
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
                  radius: 20.r,
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    item.employee.name.isNotEmpty
                        ? item.employee.name[0].toUpperCase()
                        : 'م',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.employee.name,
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
                        item.employee.phone.isEmpty
                            ? item.employee.email
                            : item.employee.phone,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                AttendanceStatusBadge(
                  checkedIn: checkedIn,
                  checkedOut: checkedOut,
                ),
              ],
            ),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16.sp,
                  color: item.activeAssignment != null
                      ? AppColors.primary
                      : AppColors.textHint,
                ),
                SizedBox(width: 6.w),
                Expanded(
                  child: Text(
                    item.activeAssignment?.locationName ??
                        'لم يتم تعيين موقع عمل',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: item.activeAssignment != null
                          ? AppColors.text
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: onAssign,
                  icon: Icon(Icons.edit_location_alt_outlined, size: 16.sp),
                  label: Text('تعيين', style: TextStyle(fontSize: 12.sp)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
