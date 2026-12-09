import 'package:attendance_app/core/utils/date_formatters.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

enum AssignmentScheduleType { daily, fixed, dateRange }

enum AssignmentEffectiveStatus { activeNow, upcoming, expired, inactive }

class AssignmentModel {
  final String id;
  final String employeeId;
  final String employeeName;
  final String locationId;
  final String locationName;
  final String locationAddress;
  final double? locationLatitude;
  final double? locationLongitude;
  final double allowedRadiusMeters;
  final String assignedBy;
  final DateTime startDate;
  final DateTime? endDate;
  final DateTime createdAt;
  final bool isActive;

  const AssignmentModel({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.locationId,
    required this.locationName,
    this.locationAddress = '',
    this.locationLatitude,
    this.locationLongitude,
    this.allowedRadiusMeters = WorkLocationModel.defaultAllowedRadiusMeters,
    required this.assignedBy,
    required this.startDate,
    this.endDate,
    required this.createdAt,
    required this.isActive,
  });

  AssignmentScheduleType get scheduleType {
    if (endDate == null) return AssignmentScheduleType.fixed;
    final startDay = AppDateFormatters.startOfDay(startDate);
    final endDay = AppDateFormatters.startOfDay(endDate!);
    if (startDay.isAtSameMomentAs(endDay)) {
      return AssignmentScheduleType.daily;
    }
    return AssignmentScheduleType.dateRange;
  }

  String get scheduleTypeLabel {
    switch (scheduleType) {
      case AssignmentScheduleType.daily:
        return 'تعيين يومي';
      case AssignmentScheduleType.fixed:
        return 'تعيين ثابت';
      case AssignmentScheduleType.dateRange:
        return 'فترة محددة';
    }
  }

  bool isEffectiveOn(DateTime date) {
    if (!isActive) return false;
    final targetDay = AppDateFormatters.startOfDay(date);
    final startDay = AppDateFormatters.startOfDay(startDate);
    if (targetDay.isBefore(startDay)) return false;
    if (endDate == null) return true;
    final endDay = AppDateFormatters.startOfDay(endDate!);
    return !targetDay.isAfter(endDay);
  }

  AssignmentEffectiveStatus statusOn(DateTime date) {
    if (!isActive) return AssignmentEffectiveStatus.inactive;
    final targetDay = AppDateFormatters.startOfDay(date);
    final startDay = AppDateFormatters.startOfDay(startDate);
    if (targetDay.isBefore(startDay)) {
      return AssignmentEffectiveStatus.upcoming;
    }
    if (endDate != null) {
      final endDay = AppDateFormatters.startOfDay(endDate!);
      if (targetDay.isAfter(endDay)) {
        return AssignmentEffectiveStatus.expired;
      }
    }
    return AssignmentEffectiveStatus.activeNow;
  }

  String statusLabelOn(DateTime date) {
    switch (statusOn(date)) {
      case AssignmentEffectiveStatus.activeNow:
        return 'نشط اليوم';
      case AssignmentEffectiveStatus.upcoming:
        return 'مجدول لاحقاً';
      case AssignmentEffectiveStatus.expired:
        return 'منتهي';
      case AssignmentEffectiveStatus.inactive:
        return 'مُستبدل / غير نشط';
    }
  }

  /// Checks whether two assignment date intervals overlap on at least one day.
  static bool rangesOverlap({
    required DateTime startA,
    DateTime? endA,
    required DateTime startB,
    DateTime? endB,
  }) {
    final sA = AppDateFormatters.startOfDay(startA);
    final eA = endA == null ? null : AppDateFormatters.startOfDay(endA);
    final sB = AppDateFormatters.startOfDay(startB);
    final eB = endB == null ? null : AppDateFormatters.startOfDay(endB);

    final aEndsBeforeBStarts = eA != null && eA.isBefore(sB);
    final bEndsBeforeAStarts = eB != null && eB.isBefore(sA);
    return !aEndsBeforeBStarts && !bEndsBeforeAStarts;
  }

  /// Selects the single applicable active assignment for [date], preferring the
  /// most recently created assignment if multiple records exist.
  static AssignmentModel? findApplicableForDate(
    List<AssignmentModel> assignments,
    DateTime date,
  ) {
    final matching = assignments
        .where((assignment) => assignment.isEffectiveOn(date))
        .toList();
    if (matching.isEmpty) return null;
    matching.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return matching.first;
  }

  factory AssignmentModel.fromJson(Map<String, dynamic> json, {String? docId}) {
    return AssignmentModel(
      id: (json['id'] as String?)?.isNotEmpty == true
          ? json['id'] as String
          : (docId ?? ''),
      employeeId: (json['employeeId'] as String?) ?? '',
      employeeName: (json['employeeName'] as String?) ?? '',
      locationId: (json['locationId'] as String?) ?? '',
      locationName: (json['locationName'] as String?) ?? '',
      locationAddress: (json['locationAddress'] as String?) ?? '',
      locationLatitude: (json['locationLatitude'] as num?)?.toDouble(),
      locationLongitude: (json['locationLongitude'] as num?)?.toDouble(),
      allowedRadiusMeters:
          (json['allowedRadiusMeters'] as num?)?.toDouble() ??
          WorkLocationModel.defaultAllowedRadiusMeters,
      assignedBy: (json['assignedBy'] as String?) ?? '',
      startDate: (json['startDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      endDate: (json['endDate'] as Timestamp?)?.toDate(),
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: (json['isActive'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'locationId': locationId,
      'locationName': locationName,
      'locationAddress': locationAddress,
      'locationLatitude': locationLatitude,
      'locationLongitude': locationLongitude,
      'allowedRadiusMeters': allowedRadiusMeters,
      'assignedBy': assignedBy,
      'startDate': Timestamp.fromDate(AppDateFormatters.startOfDay(startDate)),
      'endDate': endDate == null
          ? null
          : Timestamp.fromDate(AppDateFormatters.endOfDay(endDate!)),
      'createdAt': Timestamp.fromDate(createdAt),
      'isActive': isActive,
    };
  }
}
