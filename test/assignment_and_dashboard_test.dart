import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AssignmentModel business rules', () {
    test('detects daily, fixed, and dateRange schedule types accurately', () {
      final base = DateTime(2026, 12, 9);

      final daily = AssignmentModel(
        id: 'a1',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l1',
        locationName: 'المقر الرئيسي',
        assignedBy: 'm1',
        startDate: base,
        endDate: DateTime(2026, 12, 9, 23, 59),
        createdAt: base,
        isActive: true,
      );

      final fixed = AssignmentModel(
        id: 'a2',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l1',
        locationName: 'المقر الرئيسي',
        assignedBy: 'm1',
        startDate: base,
        endDate: null,
        createdAt: base,
        isActive: true,
      );

      final range = AssignmentModel(
        id: 'a3',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l1',
        locationName: 'المقر الرئيسي',
        assignedBy: 'm1',
        startDate: base,
        endDate: DateTime(2026, 12, 15),
        createdAt: base,
        isActive: true,
      );

      expect(daily.scheduleType, AssignmentScheduleType.daily);
      expect(fixed.scheduleType, AssignmentScheduleType.fixed);
      expect(range.scheduleType, AssignmentScheduleType.dateRange);
    });

    test('isEffectiveOn evaluates inclusive date bounds and active flag', () {
      final assignment = AssignmentModel(
        id: 'a1',
        employeeId: 'e1',
        employeeName: 'سارة',
        locationId: 'l1',
        locationName: 'فرع المعادي',
        assignedBy: 'm1',
        startDate: DateTime(2026, 12, 10),
        endDate: DateTime(2026, 12, 12),
        createdAt: DateTime(2026, 12, 9),
        isActive: true,
      );

      expect(assignment.isEffectiveOn(DateTime(2026, 12, 9)), isFalse);
      expect(assignment.isEffectiveOn(DateTime(2026, 12, 10)), isTrue);
      expect(assignment.isEffectiveOn(DateTime(2026, 12, 11)), isTrue);
      expect(assignment.isEffectiveOn(DateTime(2026, 12, 12, 18, 0)), isTrue);
      expect(assignment.isEffectiveOn(DateTime(2026, 12, 13)), isFalse);

      final inactive = AssignmentModel(
        id: 'a2',
        employeeId: 'e1',
        employeeName: 'سارة',
        locationId: 'l1',
        locationName: 'فرع المعادي',
        assignedBy: 'm1',
        startDate: DateTime(2026, 12, 10),
        endDate: null,
        createdAt: DateTime(2026, 12, 9),
        isActive: false,
      );

      expect(inactive.isEffectiveOn(DateTime(2026, 12, 11)), isFalse);
    });

    test('rangesOverlap detects overlapping and disjoint schedules', () {
      expect(
        AssignmentModel.rangesOverlap(
          startA: DateTime(2026, 12, 9),
          endA: DateTime(2026, 12, 9),
          startB: DateTime(2026, 12, 10),
          endB: DateTime(2026, 12, 10),
        ),
        isFalse,
      );

      expect(
        AssignmentModel.rangesOverlap(
          startA: DateTime(2026, 12, 9),
          endA: DateTime(2026, 12, 12),
          startB: DateTime(2026, 12, 12),
          endB: DateTime(2026, 12, 15),
        ),
        isTrue,
      );

      expect(
        AssignmentModel.rangesOverlap(
          startA: DateTime(2026, 12, 9),
          endA: null,
          startB: DateTime(2026, 12, 20),
          endB: DateTime(2026, 12, 25),
        ),
        isTrue,
      );

      expect(
        AssignmentModel.rangesOverlap(
          startA: DateTime(2026, 12, 1),
          endA: DateTime(2026, 12, 5),
          startB: DateTime(2026, 12, 10),
          endB: null,
        ),
        isFalse,
      );
    });

    test('findApplicableForDate selects latest matching active assignment', () {
      final day = DateTime(2026, 12, 9);
      final older = AssignmentModel(
        id: 'old',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l1',
        locationName: 'موقع قديم',
        assignedBy: 'm1',
        startDate: DateTime(2026, 12, 1),
        endDate: null,
        createdAt: DateTime(2026, 12, 1, 9),
        isActive: true,
      );
      final newer = AssignmentModel(
        id: 'new',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l2',
        locationName: 'موقع جديد',
        assignedBy: 'm1',
        startDate: day,
        endDate: day,
        createdAt: DateTime(2026, 12, 9, 8),
        isActive: true,
      );

      final result = AssignmentModel.findApplicableForDate([older, newer], day);
      expect(result?.id, 'new');
    });
  });

  group('ManagerDashboardData.fromRaw', () {
    test('computes real counts and maps employee assignments accurately', () {
      final today = DateTime(2026, 12, 9);
      final emp1 = UserModel(
        uid: 'u1',
        name: 'خالد',
        phone: '01011111111',
        email: 'k@example.com',
        role: UserRole.employee,
        createdAt: today,
      );
      final emp2 = UserModel(
        uid: 'u2',
        name: 'منى',
        phone: '01022222222',
        email: 'm@example.com',
        role: UserRole.employee,
        createdAt: today,
      );
      final emp3 = UserModel(
        uid: 'u3',
        name: 'عمر',
        phone: '01033333333',
        email: 'o@example.com',
        role: UserRole.employee,
        createdAt: today,
      );

      final attendances = [
        AttendanceModel(
          id: 'u1_20261209',
          uid: 'u1',
          employeeName: 'خالد',
          date: today,
          checkIn: DateTime(2026, 12, 9, 9, 0),
          checkOut: null,
        ),
        AttendanceModel(
          id: 'u2_20261209',
          uid: 'u2',
          employeeName: 'منى',
          date: today,
          checkIn: DateTime(2026, 12, 9, 8, 30),
          checkOut: DateTime(2026, 12, 9, 17, 0),
        ),
      ];

      final assignments = [
        AssignmentModel(
          id: 'a1',
          employeeId: 'u1',
          employeeName: 'خالد',
          locationId: 'loc1',
          locationName: 'المقر الرئيسي',
          assignedBy: 'mgr',
          startDate: today,
          endDate: null,
          createdAt: today,
          isActive: true,
        ),
      ];

      final locations = [
        WorkLocationModel(
          id: 'loc1',
          name: 'المقر الرئيسي',
          address: 'القاهرة',
          latitude: 30.0444,
          longitude: 31.2357,
          createdAt: today,
        ),
      ];

      final dashboard = ManagerDashboardData.fromRaw(
        employees: [emp1, emp2, emp3],
        todayAttendances: attendances,
        activeAssignments: assignments,
        workLocations: locations,
        referenceDate: today,
      );

      expect(dashboard.totalEmployees, 3);
      expect(dashboard.checkedInToday, 2);
      expect(dashboard.currentlyWorkingCount, 1);
      expect(dashboard.checkedOutCount, 1);
      expect(dashboard.notCheckedInCount, 1);
      expect(dashboard.workLocations.length, 1);
      expect(
        dashboard.employeeItems[0].activeAssignment?.locationName,
        'المقر الرئيسي',
      );
      expect(dashboard.employeeItems[2].activeAssignment, isNull);
    });
  });

  group('AttendanceModel serialization', () {
    test(
      'preserves actual GPS coordinates separate from assigned coordinates',
      () {
        final today = DateTime(2026, 12, 9);
        final model = AttendanceModel(
          id: 'u1_20261209',
          uid: 'u1',
          employeeName: 'خالد',
          date: today,
          checkIn: DateTime(2026, 12, 9, 9, 0),
          checkInLocation: const GeoPoint(30.0500, 31.2400),
          assignedLocationId: 'loc1',
          assignedLocationName: 'فرع المهندسين',
          assignedLocationCoordinates: const GeoPoint(30.0600, 31.2000),
          allowedRadiusMeters: 200,
          checkInDistanceMeters: 4005.2,
          isWithinCheckInRadius: false,
        );

        final json = model.toJson();
        final decoded = AttendanceModel.fromJson(json);

        expect(decoded.checkInLocation?.latitude, 30.0500);
        expect(decoded.assignedLocationCoordinates?.latitude, 30.0600);
        expect(decoded.assignedLocationName, 'فرع المهندسين');
        expect(decoded.checkInDistanceMeters, 4005.2);
        expect(decoded.isWithinCheckInRadius, isFalse);
      },
    );
  });
}
