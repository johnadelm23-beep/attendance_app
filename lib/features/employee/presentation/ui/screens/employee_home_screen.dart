import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_cubit.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_state.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_assigned_location_card.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_attendance_card.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_home_header.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  bool _checkedIn = false;
  bool _checkedOut = false;

  DateTime? _checkInTime;
  DateTime? _checkOutTime;
  AssignmentModel? _assignment;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          getIt<AttendanceCubit>()..loadTodayAttendance(uid: widget.user.uid),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: Builder(
              builder: (innerContext) => RefreshIndicator(
                onRefresh: () => innerContext
                    .read<AttendanceCubit>()
                    .loadTodayAttendance(uid: widget.user.uid),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 440.w),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 24.h),
                      children: [
                        EmployeeHomeHeader(
                          user: widget.user,
                          date: AppDateFormatters.formatFullArabicDate(
                            DateTime.now(),
                          ),
                        ),
                        SizedBox(height: 22.h),
                        _attendanceSection(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _attendanceSection() {
    return BlocConsumer<AttendanceCubit, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceLoaded) {
          setState(() {
            _checkedIn = state.attendance?.checkIn != null;
            _checkedOut = state.attendance?.checkOut != null;
            _checkInTime = state.attendance?.checkIn;
            _checkOutTime = state.attendance?.checkOut;
            _assignment = state.assignment;
          });
        }

        if (state is AttendanceSuccess) {
          setState(() {
            if (state.attendance != null) {
              _checkedIn = state.attendance!.checkIn != null;
              _checkedOut = state.attendance!.checkOut != null;
              _checkInTime = state.attendance!.checkIn;
              _checkOutTime = state.attendance!.checkOut;
            } else if (!_checkedIn) {
              _checkedIn = true;
              _checkInTime = DateTime.now();
            } else {
              _checkedOut = true;
              _checkOutTime = DateTime.now();
            }
            if (state.assignment != null) {
              _assignment = state.assignment;
            }
          });

          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }

        if (state is AttendanceFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Column(
          children: [
            EmployeeAttendanceCard(
              isLoading: state is AttendanceLoading,
              checkedIn: _checkedIn,
              checkedOut: _checkedOut,
              checkInTime: _checkInTime == null
                  ? '--:--'
                  : AppDateFormatters.formatArabicTime(_checkInTime!),
              checkOutTime: _checkOutTime == null
                  ? '--:--'
                  : AppDateFormatters.formatArabicTime(_checkOutTime!),
              onCheckIn: () {
                context.read<AttendanceCubit>().checkIn(
                  uid: widget.user.uid,
                  employeeName: widget.user.name,
                );
              },
              onCheckOut: () {
                context.read<AttendanceCubit>().checkOut(uid: widget.user.uid);
              },
            ),
            SizedBox(height: 18.h),
            EmployeeAssignedLocationCard(assignment: _assignment),
          ],
        );
      },
    );
  }
}
