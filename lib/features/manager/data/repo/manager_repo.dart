import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/core/utils/map_launcher_helper.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ManagerOperationException implements Exception {
  final String message;

  const ManagerOperationException(this.message);

  @override
  String toString() => message;
}

class EmployeeDetailsData {
  final UserModel employee;
  final AttendanceModel? todayAttendance;
  final AssignmentModel? activeAssignment;
  final List<AssignmentModel> assignmentHistory;

  const EmployeeDetailsData({
    required this.employee,
    required this.todayAttendance,
    required this.activeAssignment,
    required this.assignmentHistory,
  });
}

class ManagerRepo {
  final FirebaseFirestore _fireStore;

  ManagerRepo({required this._fireStore});

  Future<List<UserModel>> fetchEmployees() async {
    final snapshot = await _fireStore
        .collection('users')
        .where('role', isEqualTo: UserRole.employee)
        .get();

    final employees = snapshot.docs
        .map((doc) => UserModel.fromJson(doc.data()))
        .toList();
    employees.sort((a, b) => a.name.compareTo(b.name));
    return employees;
  }

  Future<List<AttendanceModel>> fetchTodayAttendances({DateTime? date}) async {
    final target = date ?? DateTime.now();
    final start = AppDateFormatters.startOfDay(target);
    final end = AppDateFormatters.endOfDay(target);

    final snapshot = await _fireStore
        .collection('attendance')
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .get();

    return snapshot.docs
        .map((doc) => AttendanceModel.fromJson(doc.data()))
        .toList();
  }

  Future<List<AssignmentModel>> fetchActiveAssignments() async {
    final snapshot = await _fireStore
        .collection('assignments')
        .where('isActive', isEqualTo: true)
        .get();

    return snapshot.docs
        .map((doc) => AssignmentModel.fromJson(doc.data(), docId: doc.id))
        .toList();
  }

  Future<List<WorkLocationModel>> fetchWorkLocations() async {
    final snapshot = await _fireStore.collection('workLocations').get();
    final locations = snapshot.docs
        .map((doc) => WorkLocationModel.fromJson(doc.data(), docId: doc.id))
        .toList();
    locations.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return locations;
  }

  Future<ManagerDashboardData> fetchDashboardData({DateTime? date}) async {
    final targetDate = date ?? DateTime.now();

    final results = await Future.wait([
      fetchEmployees(),
      fetchTodayAttendances(date: targetDate),
      fetchActiveAssignments(),
      fetchWorkLocations(),
    ]);

    return ManagerDashboardData.fromRaw(
      employees: results[0] as List<UserModel>,
      todayAttendances: results[1] as List<AttendanceModel>,
      activeAssignments: results[2] as List<AssignmentModel>,
      workLocations: results[3] as List<WorkLocationModel>,
      referenceDate: targetDate,
    );
  }

  Future<void> addWorkLocation({
    required String name,
    required String locationUrl,
    String description = '',
    required String managerUid,
  }) async {
    if (name.trim().isEmpty) {
      throw const ManagerOperationException('من فضلك أدخل اسم موقع العمل');
    }
    if (!MapLauncherHelper.isValidLocationUrl(locationUrl)) {
      throw const ManagerOperationException(
        'أدخل رابط خريطة صحيح يبدأ بـ http:// أو https://',
      );
    }

    final docRef = _fireStore.collection('workLocations').doc();

    await docRef.set({
      'id': docRef.id,
      'name': name.trim(),
      'locationUrl': locationUrl.trim(),
      'description': description.trim(),
      'createdBy': managerUid,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateWorkLocation({
    required String locationId,
    required String name,
    required String locationUrl,
    String description = '',
  }) async {
    if (name.trim().isEmpty) {
      throw const ManagerOperationException('من فضلك أدخل اسم موقع العمل');
    }
    if (!MapLauncherHelper.isValidLocationUrl(locationUrl)) {
      throw const ManagerOperationException(
        'أدخل رابط خريطة صحيح يبدأ بـ http:// أو https://',
      );
    }

    final locationRef = _fireStore.collection('workLocations').doc(locationId);
    final activeAssignmentsSnap = await _fireStore
        .collection('assignments')
        .where('locationId', isEqualTo: locationId)
        .where('isActive', isEqualTo: true)
        .get();

    final batch = _fireStore.batch();
    batch.update(locationRef, {
      'name': name.trim(),
      'locationUrl': locationUrl.trim(),
      'description': description.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    for (final doc in activeAssignmentsSnap.docs) {
      batch.update(doc.reference, {
        'locationName': name.trim(),
        'locationUrl': locationUrl.trim(),
        'locationDescription': description.trim(),
      });
    }

    await batch.commit();
  }

  Future<void> deleteWorkLocation({required String locationId}) async {
    final activeSnap = await _fireStore
        .collection('assignments')
        .where('locationId', isEqualTo: locationId)
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (activeSnap.docs.isNotEmpty) {
      throw const ManagerOperationException(
        'لا يمكن حذف هذا الموقع لوجود تعيينات نشطة مرتبطة به حالياً',
      );
    }

    await _fireStore.collection('workLocations').doc(locationId).delete();
  }

  Future<List<AssignmentModel>> fetchAssignmentsForEmployee(
    String employeeId,
  ) async {
    final snapshot = await _fireStore
        .collection('assignments')
        .where('employeeId', isEqualTo: employeeId)
        .get();

    final assignments = snapshot.docs
        .map((doc) => AssignmentModel.fromJson(doc.data(), docId: doc.id))
        .toList();
    assignments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return assignments;
  }

  Future<EmployeeDetailsData> fetchEmployeeDetails(UserModel employee) async {
    final now = DateTime.now();
    final year = now.year.toString();
    final month = now.month.toString().padLeft(2, '0');
    final day = now.day.toString().padLeft(2, '0');
    final todayAttendanceId = '${employee.uid}_$year$month$day';

    final results = await Future.wait([
      _fireStore.collection('attendance').doc(todayAttendanceId).get(),
      fetchAssignmentsForEmployee(employee.uid),
    ]);

    final attendanceDoc = results[0] as DocumentSnapshot<Map<String, dynamic>>;
    final history = results[1] as List<AssignmentModel>;

    final todayAttendance = attendanceDoc.exists && attendanceDoc.data() != null
        ? AttendanceModel.fromJson(attendanceDoc.data()!)
        : null;

    final activeAssignment = AssignmentModel.findApplicableForDate(
      history,
      now,
    );

    return EmployeeDetailsData(
      employee: employee,
      todayAttendance: todayAttendance,
      activeAssignment: activeAssignment,
      assignmentHistory: history,
    );
  }

  /// Creates a new assignment or updates an existing assignment while ensuring
  /// at most one active assignment exists for any overlapping date.
  /// Historical records and past attendance records are never overwritten.
  Future<void> saveAssignment({
    String? editingAssignmentId,
    required UserModel employee,
    required WorkLocationModel location,
    required String managerUid,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    final normalizedStart = AppDateFormatters.startOfDay(startDate);
    final normalizedEnd = endDate == null
        ? null
        : AppDateFormatters.endOfDay(endDate);

    if (normalizedEnd != null &&
        AppDateFormatters.startOfDay(normalizedEnd).isBefore(normalizedStart)) {
      throw const ManagerOperationException(
        'تاريخ الانتهاء يجب أن يكون مساوياً لتاريخ البدء أو بعده',
      );
    }

    final existingActiveSnap = await _fireStore
        .collection('assignments')
        .where('employeeId', isEqualTo: employee.uid)
        .where('isActive', isEqualTo: true)
        .get();

    final batch = _fireStore.batch();

    for (final doc in existingActiveSnap.docs) {
      if (editingAssignmentId != null && doc.id == editingAssignmentId) {
        continue;
      }
      final existing = AssignmentModel.fromJson(doc.data(), docId: doc.id);
      if (AssignmentModel.rangesOverlap(
        startA: normalizedStart,
        endA: normalizedEnd,
        startB: existing.startDate,
        endB: existing.endDate,
      )) {
        batch.update(doc.reference, {
          'isActive': false,
          'deactivatedAt': FieldValue.serverTimestamp(),
        });
      }
    }

    final payload = <String, dynamic>{
      'employeeId': employee.uid,
      'employeeName': employee.name,
      'locationId': location.id,
      'locationName': location.name,
      'locationUrl': location.locationUrl,
      'locationDescription': location.description,
      'assignedBy': managerUid,
      'startDate': Timestamp.fromDate(normalizedStart),
      'endDate': normalizedEnd == null
          ? null
          : Timestamp.fromDate(normalizedEnd),
      'isActive': true,
    };

    if (editingAssignmentId != null) {
      final ref = _fireStore.collection('assignments').doc(editingAssignmentId);
      batch.update(ref, {
        ...payload,
        'id': editingAssignmentId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      final ref = _fireStore.collection('assignments').doc();
      batch.set(ref, {
        ...payload,
        'id': ref.id,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Future<void> deactivateAssignment({required String assignmentId}) async {
    await _fireStore.collection('assignments').doc(assignmentId).update({
      'isActive': false,
      'deactivatedAt': FieldValue.serverTimestamp(),
    });
  }
}
