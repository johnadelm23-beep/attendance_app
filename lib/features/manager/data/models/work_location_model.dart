import 'package:cloud_firestore/cloud_firestore.dart';

class WorkLocationModel {
  final String id;
  final String name;
  final String locationUrl;
  final String description;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const WorkLocationModel({
    required this.id,
    required this.name,
    required this.locationUrl,
    this.description = '',
    this.createdBy = '',
    required this.createdAt,
    this.updatedAt,
  });

  factory WorkLocationModel.fromJson(
    Map<String, dynamic> json, {
    String? docId,
  }) {
    final rawId = json['id'] as String?;
    return WorkLocationModel(
      id: (rawId != null && rawId.isNotEmpty) ? rawId : (docId ?? ''),
      name: (json['name'] as String?) ?? '',
      locationUrl: (json['locationUrl'] as String?) ?? '',
      description:
          (json['description'] as String?) ??
          (json['address'] as String?) ??
          '',
      createdBy: (json['createdBy'] as String?) ?? '',
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (json['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'locationUrl': locationUrl,
      'description': description,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
      if (updatedAt != null) 'updatedAt': Timestamp.fromDate(updatedAt!),
    };
  }

  WorkLocationModel copyWith({
    String? id,
    String? name,
    String? locationUrl,
    String? description,
    String? createdBy,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return WorkLocationModel(
      id: id ?? this.id,
      name: name ?? this.name,
      locationUrl: locationUrl ?? this.locationUrl,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
