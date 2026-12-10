import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('MapLauncherHelper URL validation and coordinate links', () {
    test('validates http and https map URLs and rejects invalid inputs', () {
      expect(
        MapLauncherHelper.isValidLocationUrl('https://maps.app.goo.gl/example'),
        isTrue,
      );
      expect(
        MapLauncherHelper.isValidLocationUrl(
          'https://www.google.com/maps/search/?api=1&query=30.0444,31.2357',
        ),
        isTrue,
      );
      expect(
        MapLauncherHelper.isValidLocationUrl(
          'http://maps.example.com/site?id=1',
        ),
        isTrue,
      );

      expect(MapLauncherHelper.isValidLocationUrl(null), isFalse);
      expect(MapLauncherHelper.isValidLocationUrl(''), isFalse);
      expect(MapLauncherHelper.isValidLocationUrl('   '), isFalse);
      expect(MapLauncherHelper.isValidLocationUrl('not a url'), isFalse);
      expect(
        MapLauncherHelper.isValidLocationUrl('ftp://example.com'),
        isFalse,
      );
      expect(
        MapLauncherHelper.isValidLocationUrl('javascript:alert(1)'),
        isFalse,
      );
    });

    test('builds exact Google Maps coordinate URL format', () {
      final url = MapLauncherHelper.buildCoordinatesUrl(30.0444, 31.2357);
      expect(
        url,
        'https://www.google.com/maps/search/?api=1&query=30.0444,31.2357',
      );
    });
  });

  group('AssignmentModel business rules', () {
    test('detects daily, fixed, and dateRange schedule types accurately', () {
      final base = DateTime(2026, 12, 9);

      final daily = AssignmentModel(
        id: 'a1',
        employeeId: 'e1',
        employeeName: 'أحمد',
        locationId: 'l1',
        locationName: 'مشروع القاهرة',
        locationUrl: 'https://maps.app.goo.gl/example',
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
        locationName: 'مشروع القاهرة',
        locationUrl: 'https://maps.app.goo.gl/example',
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
        locationName: 'مشروع القاهرة',
        locationUrl: 'https://maps.app.goo.gl/example',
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
          locationName: 'مشروع القاهرة',
          locationUrl: 'https://maps.app.goo.gl/example',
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
          name: 'مشروع القاهرة',
          locationUrl: 'https://maps.app.goo.gl/example',
          description: 'البوابة الرئيسية',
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
        'مشروع القاهرة',
      );
      expect(dashboard.employeeItems[2].activeAssignment, isNull);
    });
  });

  group('Firestore backward compatibility & separation of locations', () {
    test(
      'AttendanceModel keeps actual GPS coordinates separate from assigned URL',
      () {
        final today = DateTime(2026, 12, 9);
        final model = AttendanceModel(
          id: 'u1_20261209',
          uid: 'u1',
          employeeName: 'خالد',
          date: today,
          checkIn: DateTime(2026, 12, 9, 9, 0),
          checkOut: DateTime(2026, 12, 9, 17, 0),
          checkInLocation: const GeoPoint(30.0500, 31.2400),
          checkOutLocation: const GeoPoint(30.0510, 31.2410),
          assignedLocationId: 'loc1',
          assignedLocationName: 'مشروع القاهرة',
          assignedLocationDescription: 'البوابة الرئيسية',
          assignedLocationUrl: 'https://maps.app.goo.gl/example',
        );

        final decoded = AttendanceModel.fromJson(model.toJson());
        expect(decoded.checkInLocation?.latitude, 30.0500);
        expect(decoded.checkOutLocation?.latitude, 30.0510);
        expect(decoded.assignedLocationName, 'مشروع القاهرة');
        expect(decoded.assignedLocationUrl, 'https://maps.app.goo.gl/example');
      },
    );

    test('parses legacy Firestore documents with missing fields safely', () {
      final legacyAttendance = AttendanceModel.fromJson({
        'id': 'u1_20261201',
        'uid': 'u1',
        'employeeName': 'خالد',
        'checkInLocation': const GeoPoint(30.01, 31.21),
      });
      expect(legacyAttendance.id, 'u1_20261201');
      expect(legacyAttendance.assignedLocationId, isNull);
      expect(legacyAttendance.assignedLocationUrl, isNull);
      expect(legacyAttendance.checkOutLocation, isNull);

      final legacyWorkLocation = WorkLocationModel.fromJson({
        'name': 'فرع قديم',
        'address': 'مدينة نصر',
        'latitude': 30.05,
        'longitude': 31.33,
      }, docId: 'legacy_loc');
      expect(legacyWorkLocation.id, 'legacy_loc');
      expect(legacyWorkLocation.name, 'فرع قديم');
      expect(legacyWorkLocation.description, 'مدينة نصر');
      expect(legacyWorkLocation.locationUrl, '');

      final legacyAssignment = AssignmentModel.fromJson({
        'employeeId': 'u1',
        'locationId': 'legacy_loc',
        'locationName': 'فرع قديم',
        'locationAddress': 'مدينة نصر',
        'isActive': true,
      }, docId: 'legacy_assign');
      expect(legacyAssignment.id, 'legacy_assign');
      expect(legacyAssignment.locationDescription, 'مدينة نصر');
      expect(legacyAssignment.locationUrl, '');
    });
  });
}
