
import 'package:attendance_app/core/service/location_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRepo {
  final FirebaseFirestore _fireStore;
  final LocationService _locationService;

  AttendanceRepo({
    required FirebaseFirestore fireStore,
    required LocationService locationService,
  }) : _fireStore = fireStore,
       _locationService = locationService;

  String _getAttendanceId(String uid, DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '${uid}_${year}${month}${day}';
  }

  Future<void> checkIn({
    required String uid,
    required String employeeName,
  }) async {
    final position = await _locationService.getCurrentLocation();

    final now = DateTime.now();
    final attendanceId = _getAttendanceId(uid, now);

    final attendanceRef = _fireStore
        .collection('attendance')
        .doc(attendanceId);

    await _fireStore.runTransaction((transaction) async {
      final document = await transaction.get(attendanceRef);

      if (document.exists) {
        final data = document.data()!;

        if (data['checkIn'] != null) {
          throw Exception('تم تسجيل الحضور بالفعل اليوم');
        }
      }

      transaction.set(
        attendanceRef,
        {
          'id': attendanceId,
          'uid': uid,
          'employeeName': employeeName,
          'date': Timestamp.fromDate(
            DateTime(now.year, now.month, now.day),
          ),
          'checkIn': FieldValue.serverTimestamp(),
          'checkOut': null,
          'checkInLocation': GeoPoint(
            position.latitude,
            position.longitude,
          ),
          'checkOutLocation': null,
        },
        SetOptions(merge: true),
      );
    });
  }

  Future<void> checkOut({
    required String uid,
  }) async {
    final position = await _locationService.getCurrentLocation();

    final now = DateTime.now();
    final attendanceId = _getAttendanceId(uid, now);

    final attendanceRef = _fireStore
        .collection('attendance')
        .doc(attendanceId);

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

      transaction.update(attendanceRef, {
        'checkOut': FieldValue.serverTimestamp(),
        'checkOutLocation': GeoPoint(
          position.latitude,
          position.longitude,
        ),
      });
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
}
