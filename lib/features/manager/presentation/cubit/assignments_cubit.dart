import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AssignmentsCubit extends Cubit<AssignmentsState> {
  final ManagerRepo _managerRepo;

  AssignmentsCubit(this._managerRepo) : super(AssignmentsInitial());

  Future<void> loadInitialData({String? selectedEmployeeId}) async {
    emit(AssignmentsLoading());
    try {
      final results = await Future.wait([
        _managerRepo.fetchEmployees(),
        _managerRepo.fetchWorkLocations(),
      ]);

      final employees = results[0] as List<UserModel>;
      final locations = results[1] as List<WorkLocationModel>;

      final targetEmployeeId =
          selectedEmployeeId ??
          (employees.isNotEmpty ? employees.first.uid : null);

      final history = targetEmployeeId == null
          ? <AssignmentModel>[]
          : await _managerRepo.fetchAssignmentsForEmployee(targetEmployeeId);

      emit(
        AssignmentsLoaded(
          employees: employees,
          locations: locations,
          history: history,
        ),
      );
    } catch (_) {
      emit(const AssignmentsFailure('تعذر تحميل بيانات التعيينات'));
    }
  }

  Future<void> loadEmployeeHistory(String employeeId) async {
    final current = state;
    if (current is! AssignmentsLoaded) return;

    emit(
      AssignmentsLoaded(
        employees: current.employees,
        locations: current.locations,
        history: current.history,
        isSubmitting: true,
      ),
    );

    try {
      final history = await _managerRepo.fetchAssignmentsForEmployee(
        employeeId,
      );
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: history,
        ),
      );
    } catch (_) {
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: current.history,
          feedbackMessage: 'تعذر تحميل سجل التعيينات',
          isErrorFeedback: true,
        ),
      );
    }
  }

  Future<bool> saveAssignment({
    String? editingAssignmentId,
    required UserModel employee,
    required WorkLocationModel location,
    required String managerUid,
    required DateTime startDate,
    DateTime? endDate,
  }) async {
    final current = state;
    if (current is! AssignmentsLoaded) return false;

    emit(
      AssignmentsLoaded(
        employees: current.employees,
        locations: current.locations,
        history: current.history,
        isSubmitting: true,
      ),
    );

    try {
      await _managerRepo.saveAssignment(
        editingAssignmentId: editingAssignmentId,
        employee: employee,
        location: location,
        managerUid: managerUid,
        startDate: startDate,
        endDate: endDate,
      );

      final updatedHistory = await _managerRepo.fetchAssignmentsForEmployee(
        employee.uid,
      );
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: updatedHistory,
          feedbackMessage: editingAssignmentId == null
              ? 'تم حفظ تعيين موقع العمل بنجاح'
              : 'تم تحديث التعيين بنجاح',
        ),
      );
      return true;
    } on ManagerOperationException catch (e) {
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: current.history,
          feedbackMessage: e.message,
          isErrorFeedback: true,
        ),
      );
      return false;
    } catch (_) {
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: current.history,
          feedbackMessage: 'تعذر حفظ التعيين، حاول مرة أخرى',
          isErrorFeedback: true,
        ),
      );
      return false;
    }
  }

  Future<void> deactivateAssignment({
    required String assignmentId,
    required String employeeId,
  }) async {
    final current = state;
    if (current is! AssignmentsLoaded) return;

    emit(
      AssignmentsLoaded(
        employees: current.employees,
        locations: current.locations,
        history: current.history,
        isSubmitting: true,
      ),
    );

    try {
      await _managerRepo.deactivateAssignment(assignmentId: assignmentId);
      final updatedHistory = await _managerRepo.fetchAssignmentsForEmployee(
        employeeId,
      );
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: updatedHistory,
          feedbackMessage: 'تم إنهاء التعيين مع الاحتفاظ بالسجل التاريخي',
        ),
      );
    } catch (_) {
      emit(
        AssignmentsLoaded(
          employees: current.employees,
          locations: current.locations,
          history: current.history,
          feedbackMessage: 'تعذر تحديث حالة التعيين',
          isErrorFeedback: true,
        ),
      );
    }
  }
}
