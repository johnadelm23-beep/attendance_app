import 'package:attendance_app/core/service/location_service.dart';
import 'package:attendance_app/features/auth/data/repo/auth_repo.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/employee/data/repo/attendance_repo.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_cubit.dart';
import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/assignments_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_cubit.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  getIt.registerLazySingleton<FirebaseAuth>(() => FirebaseAuth.instance);

  getIt.registerLazySingleton<FirebaseFirestore>(
    () => FirebaseFirestore.instance,
  );

  getIt.registerLazySingleton<LocationService>(() => LocationService());

  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepo(
      fireStore: getIt<FirebaseFirestore>(),
      firebase: getIt<FirebaseAuth>(),
    ),
  );

  getIt.registerFactory<AuthCubit>(() => AuthCubit(getIt<AuthRepo>()));

  getIt.registerLazySingleton<AttendanceRepo>(
    () => AttendanceRepo(
      fireStore: getIt<FirebaseFirestore>(),
      locationService: getIt<LocationService>(),
    ),
  );

  getIt.registerFactory<AttendanceCubit>(
    () => AttendanceCubit(getIt<AttendanceRepo>()),
  );

  getIt.registerLazySingleton<ManagerRepo>(
    () => ManagerRepo(fireStore: getIt<FirebaseFirestore>()),
  );

  getIt.registerFactory<ManagerDashboardCubit>(
    () => ManagerDashboardCubit(getIt<ManagerRepo>()),
  );

  getIt.registerFactory<WorkLocationsCubit>(
    () => WorkLocationsCubit(getIt<ManagerRepo>()),
  );

  getIt.registerFactory<AssignmentsCubit>(
    () => AssignmentsCubit(getIt<ManagerRepo>()),
  );
}
