import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceModel {
  final String id;
  final String uid;
  final String employeeName;
  final DateTime date;
  final DateTime? checkIn;
  final DateTime? checkOut;

  // Actual GPS coordinates captured at check-in and check-out.
  final GeoPoint? checkInLocation;
  final GeoPoint? checkOutLocation;

  // Separate snapshot of the assigned work location for this date.
  final String? assignmentId;
  final String? assignedLocationId;
  final String? assignedLocationName;
  final String? assignedLocationDescription;
  final String? assignedLocationUrl;

  const AttendanceModel({
    required this.id,
    required this.uid,
    required this.employeeName,
    required this.date,
    this.checkIn,
    this.checkOut,
    this.checkInLocation,
    this.checkOutLocation,
    this.assignmentId,
    this.assignedLocationId,
    this.assignedLocationName,
    this.assignedLocationDescription,
    this.assignedLocationUrl,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: (json['id'] as String?) ?? '',
      uid: (json['uid'] as String?) ?? '',
      employeeName: (json['employeeName'] as String?) ?? '',
      date: (json['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      checkIn: (json['checkIn'] as Timestamp?)?.toDate(),
      checkOut: (json['checkOut'] as Timestamp?)?.toDate(),
      checkInLocation: json['checkInLocation'] as GeoPoint?,
      checkOutLocation: json['checkOutLocation'] as GeoPoint?,
      assignmentId: json['assignmentId'] as String?,
      assignedLocationId: json['assignedLocationId'] as String?,
      assignedLocationName: json['assignedLocationName'] as String?,
      assignedLocationDescription:
          (json['assignedLocationDescription'] as String?) ??
          (json['assignedLocationAddress'] as String?),
      assignedLocationUrl: json['assignedLocationUrl'] as String?,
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
      'assignmentId': ?assignmentId,
      'assignedLocationId': ?assignedLocationId,
      'assignedLocationName': ?assignedLocationName,
      'assignedLocationDescription': ?assignedLocationDescription,
      'assignedLocationUrl': ?assignedLocationUrl,
    };
  }
}
