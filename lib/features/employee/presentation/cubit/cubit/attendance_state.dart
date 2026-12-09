import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:equatable/equatable.dart';

abstract class AttendanceState extends Equatable {
  const AttendanceState();

  @override
  List<Object?> get props => [];
}

class AttendanceInitial extends AttendanceState {}

class AttendanceLoading extends AttendanceState {}

class AttendanceSuccess extends AttendanceState {
  final AttendanceModel? attendance;
  final AssignmentModel? assignment;
  final String message;

  const AttendanceSuccess({
    required this.attendance,
    this.assignment,
    required this.message,
  });

  @override
  List<Object?> get props => [attendance, assignment, message];
}

class AttendanceFailure extends AttendanceState {
  final String message;

  const AttendanceFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class AttendanceLoaded extends AttendanceState {
  final AttendanceModel? attendance;
  final AssignmentModel? assignment;

  const AttendanceLoaded(this.attendance, {this.assignment});

  @override
  List<Object?> get props => [attendance, assignment];
}
