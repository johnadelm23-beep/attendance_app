import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkLocationsCubit extends Cubit<WorkLocationsState> {
  final ManagerRepo _managerRepo;

  WorkLocationsCubit(this._managerRepo) : super(WorkLocationsInitial());

  Future<void> loadLocations() async {
    emit(WorkLocationsLoading());
    try {
      final locations = await _managerRepo.fetchWorkLocations();
      emit(WorkLocationsLoaded(locations: locations));
    } catch (_) {
      emit(const WorkLocationsFailure('تعذر تحميل مواقع العمل'));
    }
  }

  Future<bool> addLocation({
    required String name,
    required String locationUrl,
    String description = '',
    required String managerUid,
  }) async {
    final current = state;
    final currentList = current is WorkLocationsLoaded
        ? current.locations
        : <WorkLocationModel>[];

    emit(WorkLocationsLoaded(locations: currentList, isSubmitting: true));

    try {
      await _managerRepo.addWorkLocation(
        name: name,
        locationUrl: locationUrl,
        description: description,
        managerUid: managerUid,
      );
      final updated = await _managerRepo.fetchWorkLocations();
      emit(
        WorkLocationsLoaded(
          locations: updated,
          feedbackMessage: 'تمت إضافة موقع العمل بنجاح',
        ),
      );
      return true;
    } on ManagerOperationException catch (e) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: e.message,
          isErrorFeedback: true,
        ),
      );
      return false;
    } catch (_) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: 'تعذر إضافة موقع العمل',
          isErrorFeedback: true,
        ),
      );
      return false;
    }
  }

  Future<bool> updateLocation({
    required String locationId,
    required String name,
    required String locationUrl,
    String description = '',
  }) async {
    final current = state;
    final currentList = current is WorkLocationsLoaded
        ? current.locations
        : <WorkLocationModel>[];

    emit(WorkLocationsLoaded(locations: currentList, isSubmitting: true));

    try {
      await _managerRepo.updateWorkLocation(
        locationId: locationId,
        name: name,
        locationUrl: locationUrl,
        description: description,
      );
      final updated = await _managerRepo.fetchWorkLocations();
      emit(
        WorkLocationsLoaded(
          locations: updated,
          feedbackMessage: 'تم تحديث بيانات الموقع بنجاح',
        ),
      );
      return true;
    } on ManagerOperationException catch (e) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: e.message,
          isErrorFeedback: true,
        ),
      );
      return false;
    } catch (_) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: 'تعذر تحديث موقع العمل',
          isErrorFeedback: true,
        ),
      );
      return false;
    }
  }

  Future<void> deleteLocation(String locationId) async {
    final current = state;
    final currentList = current is WorkLocationsLoaded
        ? current.locations
        : <WorkLocationModel>[];

    emit(WorkLocationsLoaded(locations: currentList, isSubmitting: true));

    try {
      await _managerRepo.deleteWorkLocation(locationId: locationId);
      final updated = await _managerRepo.fetchWorkLocations();
      emit(
        WorkLocationsLoaded(
          locations: updated,
          feedbackMessage: 'تم حذف موقع العمل بنجاح',
        ),
      );
    } on ManagerOperationException catch (e) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: e.message,
          isErrorFeedback: true,
        ),
      );
    } catch (_) {
      emit(
        WorkLocationsLoaded(
          locations: currentList,
          feedbackMessage: 'تعذر حذف موقع العمل',
          isErrorFeedback: true,
        ),
      );
    }
  }
}
