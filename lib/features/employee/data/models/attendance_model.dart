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

  // Snapshot of the applicable work location assignment for this date.
  final String? assignmentId;
  final String? assignedLocationId;
  final String? assignedLocationName;
  final String? assignedLocationAddress;
  final GeoPoint? assignedLocationCoordinates;
  final double? allowedRadiusMeters;

  // Distance comparisons between actual GPS and assigned work location.
  final double? checkInDistanceMeters;
  final double? checkOutDistanceMeters;
  final bool? isWithinCheckInRadius;
  final bool? isWithinCheckOutRadius;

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
    this.assignedLocationAddress,
    this.assignedLocationCoordinates,
    this.allowedRadiusMeters,
    this.checkInDistanceMeters,
    this.checkOutDistanceMeters,
    this.isWithinCheckInRadius,
    this.isWithinCheckOutRadius,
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
      assignedLocationAddress: json['assignedLocationAddress'] as String?,
      assignedLocationCoordinates:
          json['assignedLocationCoordinates'] as GeoPoint?,
      allowedRadiusMeters: (json['allowedRadiusMeters'] as num?)?.toDouble(),
      checkInDistanceMeters: (json['checkInDistanceMeters'] as num?)
          ?.toDouble(),
      checkOutDistanceMeters: (json['checkOutDistanceMeters'] as num?)
          ?.toDouble(),
      isWithinCheckInRadius: json['isWithinCheckInRadius'] as bool?,
      isWithinCheckOutRadius: json['isWithinCheckOutRadius'] as bool?,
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
      if (assignmentId != null) 'assignmentId': assignmentId,
      if (assignedLocationId != null) 'assignedLocationId': assignedLocationId,
      if (assignedLocationName != null)
        'assignedLocationName': assignedLocationName,
      if (assignedLocationAddress != null)
        'assignedLocationAddress': assignedLocationAddress,
      if (assignedLocationCoordinates != null)
        'assignedLocationCoordinates': assignedLocationCoordinates,
      if (allowedRadiusMeters != null)
        'allowedRadiusMeters': allowedRadiusMeters,
      if (checkInDistanceMeters != null)
        'checkInDistanceMeters': checkInDistanceMeters,
      if (checkOutDistanceMeters != null)
        'checkOutDistanceMeters': checkOutDistanceMeters,
      if (isWithinCheckInRadius != null)
        'isWithinCheckInRadius': isWithinCheckInRadius,
      if (isWithinCheckOutRadius != null)
        'isWithinCheckOutRadius': isWithinCheckOutRadius,
    };
  }
}
