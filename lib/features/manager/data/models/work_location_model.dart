import 'package:cloud_firestore/cloud_firestore.dart';

class WorkLocationModel {
  static const double defaultAllowedRadiusMeters = 200.0;

  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double allowedRadiusMeters;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const WorkLocationModel({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.allowedRadiusMeters = defaultAllowedRadiusMeters,
    this.createdBy = '',
    required this.createdAt,
    this.updatedAt,
  });

  factory WorkLocationModel.fromJson(
    Map<String, dynamic> json, {
    String? docId,
  }) {
    return WorkLocationModel(
      id: (json['id'] as String?)?.isNotEmpty == true
          ? json['id'] as String
          : (docId ?? ''),
      name: (json['name'] as String?) ?? '',
      address: (json['address'] as String?) ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      allowedRadiusMeters:
          (json['allowedRadiusMeters'] as num?)?.toDouble() ??
          defaultAllowedRadiusMeters,
      createdBy: (json['createdBy'] as String?) ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'allowedRadiusMeters': allowedRadiusMeters,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  WorkLocationModel copyWith({
    String? id,
    String? name,
    String? address,
    double? latitude,
    double? longitude,
    double? allowedRadiusMeters,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkLocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      allowedRadiusMeters: allowedRadiusMeters ?? this.allowedRadiusMeters,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
