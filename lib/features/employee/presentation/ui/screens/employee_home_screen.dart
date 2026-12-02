
import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_cubit.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_state.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_home_header.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_attendance_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EmployeeHomeScreen extends StatefulWidget {
  const EmployeeHomeScreen({
    super.key,
    required this.user,
  });

  final UserModel user;

  @override
  State<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends State<EmployeeHomeScreen> {
  bool _checkedIn = false;
  bool _checkedOut = false;

  DateTime? _checkInTime;
  DateTime? _checkOutTime;

  static const _days = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  String _date(DateTime date) {
    return '${_days[date.weekday - 1]}، ${date.day} ${_months[date.month - 1]} ${date.year}';
  }

  String _time(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');

    return '${hour.toString().padLeft(2, '0')}:$minute ${date.hour < 12 ? 'ص' : 'م'}';
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AttendanceCubit>()
        ..loadTodayAttendance(uid: widget.user.uid),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          bottomNavigationBar: NavigationBar(
            selectedIndex: 0,
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primaryLight,
            elevation: 0,
            onDestinationSelected: (_) {},
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'الرئيسية',
              ),
              NavigationDestination(
                icon: Icon(Icons.history_rounded),
                label: 'سجلّي',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'حسابي',
              ),
            ],
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: 440.w),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    20.w,
                    24.h,
                    20.w,
                    24.h,
                  ),
                  children: [
                    EmployeeHomeHeader(
                      user: widget.user,
                      date: _date(DateTime.now()),
                    ),
                    SizedBox(height: 28.h),
                    _attendanceCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _attendanceCard() {
    return BlocConsumer<AttendanceCubit, AttendanceState>(
      listener: (context, state) {
        if (state is AttendanceLoaded) {
          setState(() {
            _checkedIn = state.attendance?.checkIn != null;
            _checkedOut = state.attendance?.checkOut != null;
            _checkInTime = state.attendance?.checkIn;
            _checkOutTime = state.attendance?.checkOut;
          });
        }

        if (state is AttendanceSuccess) {
          setState(() {
            if (!_checkedIn) {
              _checkedIn = true;
              _checkInTime = DateTime.now();
            } else {
              _checkedOut = true;
              _checkOutTime = DateTime.now();
            }
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }

        if (state is AttendanceFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      builder: (context, state) {
        return EmployeeAttendanceCard(
          isLoading: state is AttendanceLoading,
          checkedIn: _checkedIn,
          checkedOut: _checkedOut,
          checkInTime: _checkInTime == null
              ? '--:--'
              : _time(_checkInTime!),
          checkOutTime: _checkOutTime == null
              ? '--:--'
              : _time(_checkOutTime!),
          onCheckIn: () {
            context.read<AttendanceCubit>().checkIn(
                  uid: widget.user.uid,
                  employeeName: widget.user.name,
                );
          },
          onCheckOut: () {
            context.read<AttendanceCubit>().checkOut(
                  uid: widget.user.uid,
                );
          },
        );
      },
    );
  }
}
