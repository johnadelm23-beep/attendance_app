import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:equatable/equatable.dart';

abstract class AssignmentsState extends Equatable {
  const AssignmentsState();

  @override
  List<Object?> get props => [];
}

class AssignmentsInitial extends AssignmentsState {}

class AssignmentsLoading extends AssignmentsState {}

class AssignmentsLoaded extends AssignmentsState {
  final List<UserModel> employees;
  final List<WorkLocationModel> locations;
  final List<AssignmentModel> history;
  final bool isSubmitting;
  final String? feedbackMessage;
  final bool isErrorFeedback;

  const AssignmentsLoaded({
    required this.employees,
    required this.locations,
    required this.history,
    this.isSubmitting = false,
    this.feedbackMessage,
    this.isErrorFeedback = false,
  });

  @override
  List<Object?> get props => [
    employees,
    locations,
    history,
    isSubmitting,
    feedbackMessage,
    isErrorFeedback,
  ];
}

class AssignmentsFailure extends AssignmentsState {
  final String message;

  const AssignmentsFailure(this.message);

  @override
  List<Object?> get props => [message];
}
