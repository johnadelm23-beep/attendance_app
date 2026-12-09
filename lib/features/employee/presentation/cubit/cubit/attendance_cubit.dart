import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/employee/data/repo/attendance_repo.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_state.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AttendanceCubit extends Cubit<AttendanceState> {
  final AttendanceRepo _attendanceRepo;

  AttendanceCubit(this._attendanceRepo) : super(AttendanceInitial());

  Future<void> checkIn({
    required String uid,
    required String employeeName,
  }) async {
    emit(AttendanceLoading());

    try {
      await _attendanceRepo.checkIn(uid: uid, employeeName: employeeName);
      final loaded = await _fetchTodayData(uid);

      emit(
        AttendanceSuccess(
          attendance: loaded.$1,
          assignment: loaded.$2,
          message: 'تم تسجيل الحضور بنجاح',
        ),
      );
    } catch (e) {
      emit(AttendanceFailure(_getErrorMessage(e)));
    }
  }

  Future<void> checkOut({required String uid}) async {
    emit(AttendanceLoading());

    try {
      await _attendanceRepo.checkOut(uid: uid);
      final loaded = await _fetchTodayData(uid);

      emit(
        AttendanceSuccess(
          attendance: loaded.$1,
          assignment: loaded.$2,
          message: 'تم تسجيل الانصراف بنجاح',
        ),
      );
    } catch (e) {
      emit(AttendanceFailure(_getErrorMessage(e)));
    }
  }

  Future<void> loadTodayAttendance({required String uid}) async {
    emit(AttendanceLoading());

    try {
      final loaded = await _fetchTodayData(uid);
      emit(AttendanceLoaded(loaded.$1, assignment: loaded.$2));
    } catch (e) {
      emit(AttendanceFailure(_getErrorMessage(e)));
    }
  }

  Future<(AttendanceModel?, AssignmentModel?)> _fetchTodayData(
    String uid,
  ) async {
    final data = await _attendanceRepo.getTodayAttendance(uid: uid);
    final assignment = await _attendanceRepo.getApplicableAssignmentForDate(
      uid: uid,
      date: DateTime.now(),
    );

    final attendance = data == null ? null : AttendanceModel.fromJson(data);
    return (attendance, assignment);
  }

  String _getErrorMessage(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');

    if (message.contains('location') ||
        message.contains('موقع') ||
        message.contains('إذن')) {
      return message;
    }

    if (message.contains('already') || message.contains('بالفعل')) {
      return message;
    }

    if (message.contains('الحضور')) {
      return message;
    }

    return 'حدث خطأ أثناء تسجيل الحضور، حاول مرة أخرى';
  }
}
