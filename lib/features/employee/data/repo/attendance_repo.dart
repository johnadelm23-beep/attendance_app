import 'package:attendance_app/core/service/location_service.dart';
import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRepo {
  final FirebaseFirestore _fireStore;
  final LocationService _locationService;

  AttendanceRepo({required this._fireStore, required this._locationService});

  String _getAttendanceId(String uid, DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${uid}_$year$month$day';
  }

  Future<AssignmentModel?> getApplicableAssignmentForDate({
    required String uid,
    required DateTime date,
  }) async {
    final snapshot = await _fireStore
        .collection('assignments')
        .where('employeeId', isEqualTo: uid)
        .where('isActive', isEqualTo: true)
        .get();

    final assignments = snapshot.docs
        .map((doc) => AssignmentModel.fromJson(doc.data(), docId: doc.id))
        .toList();

    return AssignmentModel.findApplicableForDate(assignments, date);
  }

  Future<void> checkIn({
    required String uid,
    required String employeeName,
  }) async {
    final position = await _locationService.getCurrentLocation();

    final now = DateTime.now();
    final attendanceId = _getAttendanceId(uid, now);
    final assignment = await getApplicableAssignmentForDate(
      uid: uid,
      date: now,
    );

    final GeoPoint? assignedCoords =
        (assignment?.locationLatitude != null &&
            assignment?.locationLongitude != null)
        ? GeoPoint(assignment!.locationLatitude!, assignment.locationLongitude!)
        : null;

    double? distanceMeters;
    bool? isWithinRadius;
    if (assignedCoords != null && assignment != null) {
      distanceMeters = _locationService.distanceBetweenMeters(
        startLatitude: position.latitude,
        startLongitude: position.longitude,
        endLatitude: assignedCoords.latitude,
        endLongitude: assignedCoords.longitude,
      );
      isWithinRadius = distanceMeters <= assignment.allowedRadiusMeters;
    }

    final attendanceRef = _fireStore.collection('attendance').doc(attendanceId);

    await _fireStore.runTransaction((transaction) async {
      final document = await transaction.get(attendanceRef);

      if (document.exists) {
        final data = document.data()!;

        if (data['checkIn'] != null) {
          throw Exception('تم تسجيل الحضور بالفعل اليوم');
        }
      }

      transaction.set(attendanceRef, {
        'id': attendanceId,
        'uid': uid,
        'employeeName': employeeName,
        'date': Timestamp.fromDate(AppDateFormatters.startOfDay(now)),
        'checkIn': FieldValue.serverTimestamp(),
        'checkOut': null,
        'checkInLocation': GeoPoint(position.latitude, position.longitude),
        'checkOutLocation': null,
        if (assignment != null) ...{
          'assignmentId': assignment.id,
          'assignedLocationId': assignment.locationId,
          'assignedLocationName': assignment.locationName,
          'assignedLocationAddress': assignment.locationAddress,
          'allowedRadiusMeters': assignment.allowedRadiusMeters,
        },
        'assignedLocationCoordinates': ?assignedCoords,
        'checkInDistanceMeters': ?distanceMeters,
        'isWithinCheckInRadius': ?isWithinRadius,
      }, SetOptions(merge: true));
    });
  }

  Future<void> checkOut({required String uid}) async {
    final position = await _locationService.getCurrentLocation();

    final now = DateTime.now();
    final attendanceId = _getAttendanceId(uid, now);
    final assignment = await getApplicableAssignmentForDate(
      uid: uid,
      date: now,
    );

    final attendanceRef = _fireStore.collection('attendance').doc(attendanceId);

    await _fireStore.runTransaction((transaction) async {
      final document = await transaction.get(attendanceRef);

      if (!document.exists) {
        throw Exception('يجب تسجيل الحضور أولاً');
      }

      final data = document.data()!;

      if (data['checkIn'] == null) {
        throw Exception('يجب تسجيل الحضور أولاً');
      }

      if (data['checkOut'] != null) {
        throw Exception('تم تسجيل الانصراف بالفعل');
      }

      final existingAssignedCoords =
          data['assignedLocationCoordinates'] as GeoPoint?;
      final GeoPoint? targetCoords =
          existingAssignedCoords ??
          ((assignment?.locationLatitude != null &&
                  assignment?.locationLongitude != null)
              ? GeoPoint(
                  assignment!.locationLatitude!,
                  assignment.locationLongitude!,
                )
              : null);

      final double? allowedRadius =
          (data['allowedRadiusMeters'] as num?)?.toDouble() ??
          assignment?.allowedRadiusMeters;

      double? checkOutDistanceMeters;
      bool? isWithinCheckOutRadius;
      if (targetCoords != null) {
        checkOutDistanceMeters = _locationService.distanceBetweenMeters(
          startLatitude: position.latitude,
          startLongitude: position.longitude,
          endLatitude: targetCoords.latitude,
          endLongitude: targetCoords.longitude,
        );
        if (allowedRadius != null) {
          isWithinCheckOutRadius = checkOutDistanceMeters <= allowedRadius;
        }
      }

      final updateData = <String, dynamic>{
        'checkOut': FieldValue.serverTimestamp(),
        'checkOutLocation': GeoPoint(position.latitude, position.longitude),
        'checkOutDistanceMeters': ?checkOutDistanceMeters,
        'isWithinCheckOutRadius': ?isWithinCheckOutRadius,
      };

      // Backfill assignment snapshot if attendance was created before assignment.
      if (data['assignedLocationId'] == null && assignment != null) {
        updateData['assignmentId'] = assignment.id;
        updateData['assignedLocationId'] = assignment.locationId;
        updateData['assignedLocationName'] = assignment.locationName;
        updateData['assignedLocationAddress'] = assignment.locationAddress;
        updateData['allowedRadiusMeters'] = assignment.allowedRadiusMeters;
        if (targetCoords != null) {
          updateData['assignedLocationCoordinates'] = targetCoords;
        }
      }

      transaction.update(attendanceRef, updateData);
    });
  }

  Future<Map<String, dynamic>?> getTodayAttendance({
    required String uid,
  }) async {
    final now = DateTime.now();
    final attendanceId = _getAttendanceId(uid, now);

    final document = await _fireStore
        .collection('attendance')
        .doc(attendanceId)
        .get();

    if (!document.exists) {
      return null;
    }

    return document.data();
  }

  Future<List<AttendanceModel>> getEmployeeAttendanceHistory({
    required String uid,
  }) async {
    final snapshot = await _fireStore
        .collection('attendance')
        .where('uid', isEqualTo: uid)
        .get();

    final records = snapshot.docs
        .map((doc) => AttendanceModel.fromJson(doc.data()))
        .toList();
    records.sort((a, b) => b.date.compareTo(a.date));
    return records;
  }
}
