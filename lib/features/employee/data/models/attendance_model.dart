
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String uid;
  final String employeeName;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;
  final GeoPoint? checkInLocation;
  final GeoPoint? checkOutLocation;

  const AttendanceModel({
    required this.id,
    required this.uid,
    required this.employeeName,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.checkInLocation,
    this.checkOutLocation,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'] ?? '',
      uid: json['uid'] ?? '',
      employeeName: json['employeeName'] ?? '',
      date: (json['date'] as Timestamp).toDate(),
      checkIn: (json['checkIn'] as Timestamp?)?.toDate(),
      checkOut: (json['checkOut'] as Timestamp?)?.toDate(),
      checkInLocation: json['checkInLocation'] as GeoPoint?,
      checkOutLocation: json['checkOutLocation'] as GeoPoint?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'uid': uid,
      'employeeName': employeeName,
      'date': Timestamp.fromDate(date),
      'checkIn': checkIn == null ? null : Timestamp.fromDate(checkIn!),
      'checkOut': checkOut == null ? null : Timestamp.fromDate(checkOut!),
      'checkInLocation': checkInLocation,
      'checkOutLocation': checkOutLocation,
    };
  }
}
