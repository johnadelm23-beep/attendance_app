import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:equatable/equatable.dart';

abstract class ManagerDashboardState extends Equatable {
  const ManagerDashboardState();

  @override
  List<Object?> get props => [];
}

class ManagerDashboardInitial extends ManagerDashboardState {}

class ManagerDashboardLoading extends ManagerDashboardState {}

class ManagerDashboardLoaded extends ManagerDashboardState {
  final ManagerDashboardData data;

  const ManagerDashboardLoaded(this.data);

  @override
  List<Object?> get props => [data];
}

class ManagerDashboardFailure extends ManagerDashboardState {
  final String message;

  const ManagerDashboardFailure(this.message);

  @override
  List<Object?> get props => [message];
}
