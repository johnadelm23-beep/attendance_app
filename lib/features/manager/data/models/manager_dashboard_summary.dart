import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';

enum EmployeeTodayStatus { notCheckedIn, working, checkedOut }

class EmployeeOverviewItem {
  final UserModel employee;
  final AttendanceModel? todayAttendance;
  final AssignmentModel? activeAssignment;

  const EmployeeOverviewItem({
    required this.employee,
    required this.todayAttendance,
    required this.activeAssignment,
  });

  EmployeeTodayStatus get status {
    final attendance = todayAttendance;
    if (attendance == null || attendance.checkIn == null) {
      return EmployeeTodayStatus.notCheckedIn;
    }
    if (attendance.checkOut == null) {
      return EmployeeTodayStatus.working;
    }
    return EmployeeTodayStatus.checkedOut;
  }
}

class ManagerDashboardData {
  final int totalEmployees;
  final int checkedInToday;
  final int notCheckedInCount;
  final int checkedOutCount;
  final int currentlyWorkingCount;
  final List<EmployeeOverviewItem> employeeItems;
  final List<AttendanceModel> todayAttendances;
  final List<WorkLocationModel> workLocations;

  const ManagerDashboardData({
    required this.totalEmployees,
    required this.checkedInToday,
    required this.notCheckedInCount,
    required this.checkedOutCount,
    required this.currentlyWorkingCount,
    required this.employeeItems,
    required this.todayAttendances,
    required this.workLocations,
  });

  factory ManagerDashboardData.fromRaw({
    required List<UserModel> employees,
    required List<AttendanceModel> todayAttendances,
    required List<AssignmentModel> activeAssignments,
    required List<WorkLocationModel> workLocations,
    DateTime? referenceDate,
  }) {
    final targetDate = referenceDate ?? DateTime.now();

    final attendanceByUid = <String, AttendanceModel>{
      for (final record in todayAttendances) record.uid: record,
    };

    final assignmentsByUid = <String, List<AssignmentModel>>{};
    for (final assignment in activeAssignments) {
      assignmentsByUid
          .putIfAbsent(assignment.employeeId, () => [])
          .add(assignment);
    }

    int checkedInCount = 0;
    int notCheckedIn = 0;
    int checkedOut = 0;
    int working = 0;

    final items = <EmployeeOverviewItem>[];
    for (final employee in employees) {
      final attendance = attendanceByUid[employee.uid];
      final applicableAssignment = AssignmentModel.findApplicableForDate(
        assignmentsByUid[employee.uid] ?? const [],
        targetDate,
      );

      final item = EmployeeOverviewItem(
        employee: employee,
        todayAttendance: attendance,
        activeAssignment: applicableAssignment,
      );

      switch (item.status) {
        case EmployeeTodayStatus.notCheckedIn:
          notCheckedIn++;
          break;
        case EmployeeTodayStatus.working:
          checkedInCount++;
          working++;
          break;
        case EmployeeTodayStatus.checkedOut:
          checkedInCount++;
          checkedOut++;
          break;
      }

      items.add(item);
    }

    final sortedAttendances = [...todayAttendances]
      ..sort((a, b) {
        final aTime = a.checkIn ?? a.date;
        final bTime = b.checkIn ?? b.date;
        return bTime.compareTo(aTime);
      });

    return ManagerDashboardData(
      totalEmployees: employees.length,
      checkedInToday: checkedInCount,
      notCheckedInCount: notCheckedIn,
      checkedOutCount: checkedOut,
      currentlyWorkingCount: working,
      employeeItems: items,
      todayAttendances: sortedAttendances,
      workLocations: workLocations,
    );
  }
}
