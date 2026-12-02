
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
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
  final String message;

  const AttendanceSuccess({
    required this.attendance,
    required this.message,
  });

  @override
  List<Object?> get props => [attendance, message];
}

class AttendanceFailure extends AttendanceState {
  final String message;

  const AttendanceFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class AttendanceLoaded extends AttendanceState {
  final AttendanceModel? attendance;

  const AttendanceLoaded(this.attendance);

  @override
  List<Object?> get props => [attendance];
}
