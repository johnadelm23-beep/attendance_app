import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManagerDashboardCubit extends Cubit<ManagerDashboardState> {
  final ManagerRepo _managerRepo;

  ManagerDashboardCubit(this._managerRepo) : super(ManagerDashboardInitial());

  Future<void> loadDashboard() async {
    emit(ManagerDashboardLoading());
    try {
      final data = await _managerRepo.fetchDashboardData();
      emit(ManagerDashboardLoaded(data));
    } catch (_) {
      emit(const ManagerDashboardFailure('تعذر تحميل لوحة تحكم المدير'));
    }
  }
}
