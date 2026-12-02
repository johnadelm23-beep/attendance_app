
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/employee/data/repo/attendance_repo.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_state.dart';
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
      await _attendanceRepo.checkIn(
        uid: uid,
        employeeName: employeeName,
      );

      emit(
        AttendanceSuccess(
          attendance: null,
          message: 'تم تسجيل الحضور بنجاح',
        ),
      );
    } catch (e) {
      emit(AttendanceFailure(_getErrorMessage(e)));
    }
  }

  Future<void> checkOut({
    required String uid,
  }) async {
    emit(AttendanceLoading());

    try {
      await _attendanceRepo.checkOut(uid: uid);

      emit(
        AttendanceSuccess(
          attendance: null,
          message: 'تم تسجيل الانصراف بنجاح',
        ),
      );
    } catch (e) {
      emit(AttendanceFailure(_getErrorMessage(e)));
    }
  }

  String _getErrorMessage(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');

    if (message.contains('location') ||
        message.contains('موقع') ||
        message.contains('إذن')) {
      return message;
    }

    if (message.contains('already') ||
        message.contains('بالفعل')) {
      return message;
    }

    if (message.contains('الحضور')) {
      return message;
    }

    return 'حدث خطأ أثناء تسجيل الحضور، حاول مرة أخرى';
  }

  Future<void> loadTodayAttendance({
  required String uid,
}) async {
  emit(AttendanceLoading());

  try {
    final data = await _attendanceRepo.getTodayAttendance(uid: uid);

    if (data == null) {
      emit(const AttendanceLoaded(null));
      return;
    }

    final attendance = AttendanceModel.fromJson(data);

    emit(AttendanceLoaded(attendance));
  } catch (e) {
    emit(AttendanceFailure(_getErrorMessage(e)));
  }
}
}
