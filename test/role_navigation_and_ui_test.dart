import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/navigation/role_router.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/auth/data/repo/auth_repo.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/auth_gate_screen.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/login_screen.dart';
import 'package:attendance_app/features/employee/data/models/attendance_model.dart';
import 'package:attendance_app/features/employee/data/repo/attendance_repo.dart';
import 'package:attendance_app/features/employee/presentation/cubit/cubit/attendance_cubit.dart';
import 'package:attendance_app/features/employee/presentation/ui/widgets/employee_assigned_location_card.dart';
import 'package:attendance_app/features/main%20shell/presentation/ui/screens/main_shell/main_shell_screen.dart';
import 'package:attendance_app/features/manager/data/models/assignment_model.dart';
import 'package:attendance_app/features/manager/data/models/manager_dashboard_summary.dart';
import 'package:attendance_app/features/manager/data/models/work_location_model.dart';
import 'package:attendance_app/features/manager/data/repo/manager_repo.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_cubit.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/manager_home_screen.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepo implements AuthRepo {
  _FakeAuthRepo({this.profile, this.error});

  final UserModel? profile;
  final Object? error;

  @override
  Future<UserModel?> getCurrentUserProfile() async {
    if (error != null) throw error!;
    return profile;
  }

  @override
  Future<UserModel> login({required String email, required String password}) {
    throw UnimplementedError();
  }

  @override
  Future<void> logout() async {}

  @override
  Future<UserModel> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) {
    throw UnimplementedError();
  }
}

class _FakeManagerRepo extends ManagerRepo {
  _FakeManagerRepo() : super(fireStore: _DummyFirestore());

  @override
  Future<ManagerDashboardData> fetchDashboardData({DateTime? date}) async {
    return const ManagerDashboardData(
      totalEmployees: 0,
      checkedInToday: 0,
      notCheckedInCount: 0,
      checkedOutCount: 0,
      currentlyWorkingCount: 0,
      employeeItems: [],
      todayAttendances: [],
      workLocations: [],
    );
  }

  @override
  Future<List<WorkLocationModel>> fetchWorkLocations() async => [];
}

class _FakeAttendanceRepo implements AttendanceRepo {
  @override
  Future<void> checkIn({
    required String uid,
    required String employeeName,
  }) async {}

  @override
  Future<void> checkOut({required String uid}) async {}

  @override
  Future<AssignmentModel?> getApplicableAssignmentForDate({
    required String uid,
    required DateTime date,
  }) async => null;

  @override
  Future<List<AttendanceModel>> getEmployeeAttendanceHistory({
    required String uid,
  }) async => [];

  @override
  Future<Map<String, dynamic>?> getTodayAttendance({
    required String uid,
  }) async => null;
}

class _DummyFirestore implements FirebaseFirestore {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Widget _wrapWithScreenUtil(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(375, 812),
    minTextAdapt: true,
    builder: (_, w) => MaterialApp(home: w),
    child: child,
  );
}

void main() {
  setUp(() async {
    await getIt.reset();
  });

  group('UserRole and RoleRouter', () {
    test('validates employee and manager roles strictly', () {
      expect(UserRole.isValid('employee'), isTrue);
      expect(UserRole.isValid('manager'), isTrue);
      expect(UserRole.isValid('admin'), isFalse);
      expect(UserRole.isValid(''), isFalse);
      expect(UserRole.isValid(null), isFalse);
    });

    test('RoleRouter builds correct home screen for manager vs employee', () {
      final manager = UserModel(
        uid: 'm1',
        name: 'مدير',
        phone: '01000000000',
        email: 'm@example.com',
        role: UserRole.manager,
        createdAt: DateTime(2026),
      );
      final employee = UserModel(
        uid: 'e1',
        name: 'موظف',
        phone: '01011111111',
        email: 'e@example.com',
        role: UserRole.employee,
        createdAt: DateTime(2026),
      );

      expect(RoleRouter.buildHomeForUser(manager), isA<ManagerHomeScreen>());
      expect(RoleRouter.buildHomeForUser(employee), isA<MainShellScreen>());
    });
  });

  group('AuthGateScreen session & role routing', () {
    testWidgets('routes unauthenticated user to LoginScreen', (tester) async {
      getIt.registerFactory<AuthCubit>(() => AuthCubit(_FakeAuthRepo()));

      await tester.pumpWidget(_wrapWithScreenUtil(const AuthGateScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
    });

    testWidgets('routes authenticated manager to ManagerHomeScreen', (
      tester,
    ) async {
      final manager = UserModel(
        uid: 'm1',
        name: 'أحمد المدير',
        phone: '01000000000',
        email: 'manager@example.com',
        role: UserRole.manager,
        createdAt: DateTime(2026),
      );
      final fakeManagerRepo = _FakeManagerRepo();

      getIt.registerFactory<AuthCubit>(
        () => AuthCubit(_FakeAuthRepo(profile: manager)),
      );
      getIt.registerFactory<ManagerDashboardCubit>(
        () => ManagerDashboardCubit(fakeManagerRepo),
      );
      getIt.registerFactory<WorkLocationsCubit>(
        () => WorkLocationsCubit(fakeManagerRepo),
      );

      await tester.pumpWidget(_wrapWithScreenUtil(const AuthGateScreen()));
      await tester.pumpAndSettle();

      expect(find.byType(ManagerHomeScreen), findsOneWidget);
      expect(find.text('لوحة تحكم المدير'), findsOneWidget);
    });

    testWidgets('shows error view when Firestore profile is missing/invalid', (
      tester,
    ) async {
      getIt.registerFactory<AuthCubit>(
        () => AuthCubit(
          _FakeAuthRepo(
            error: const AuthProfileException('صلاحية الحساب غير صالحة.'),
          ),
        ),
      );

      await tester.pumpWidget(_wrapWithScreenUtil(const AuthGateScreen()));
      await tester.pumpAndSettle();

      expect(find.text('صلاحية الحساب غير صالحة.'), findsOneWidget);
      expect(find.text('العودة إلى تسجيل الدخول'), findsOneWidget);
    });
  });

  group('Authorization & Employee Assignment Card UI', () {
    testWidgets('ManagerHomeScreen blocks non-manager users', (tester) async {
      final employee = UserModel(
        uid: 'e1',
        name: 'موظف',
        phone: '01011111111',
        email: 'e@example.com',
        role: UserRole.employee,
        createdAt: DateTime(2026),
      );

      await tester.pumpWidget(
        _wrapWithScreenUtil(ManagerHomeScreen(user: employee)),
      );
      await tester.pumpAndSettle();

      expect(find.text('غير مصرح لك بالوصول إلى لوحة المدير.'), findsOneWidget);
    });

    testWidgets(
      'EmployeeAssignedLocationCard renders empty and assigned states',
      (tester) async {
        await tester.pumpWidget(
          _wrapWithScreenUtil(
            const Scaffold(
              body: EmployeeAssignedLocationCard(assignment: null),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('لم يتم تعيين موقع عمل لك بعد.'), findsOneWidget);

        final assignment = AssignmentModel(
          id: 'a1',
          employeeId: 'e1',
          employeeName: 'سارة',
          locationId: 'loc1',
          locationName: 'المقر الرئيسي',
          locationAddress: 'شارع التسعين، التجمع الخامس',
          locationLatitude: 30.0200,
          locationLongitude: 31.4800,
          allowedRadiusMeters: 200,
          assignedBy: 'm1',
          startDate: DateTime(2026, 12, 1),
          endDate: null,
          createdAt: DateTime(2026, 12, 1),
          isActive: true,
        );

        await tester.pumpWidget(
          _wrapWithScreenUtil(
            Scaffold(
              body: SingleChildScrollView(
                child: EmployeeAssignedLocationCard(assignment: assignment),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('المقر الرئيسي'), findsAtLeastNWidgets(1));
        expect(find.text('شارع التسعين، التجمع الخامس'), findsOneWidget);
        expect(find.text('الاتجاهات'), findsOneWidget);
      },
    );

    testWidgets(
      'AuthGateScreen routes authenticated employee to MainShellScreen',
      (tester) async {
        final employee = UserModel(
          uid: 'e1',
          name: 'سارة',
          phone: '01011111111',
          email: 'e@example.com',
          role: UserRole.employee,
          createdAt: DateTime(2026),
        );
        final fakeAttendanceRepo = _FakeAttendanceRepo();

        getIt.registerFactory<AuthCubit>(
          () => AuthCubit(_FakeAuthRepo(profile: employee)),
        );
        getIt.registerLazySingleton<AttendanceRepo>(() => fakeAttendanceRepo);
        getIt.registerFactory<AttendanceCubit>(
          () => AttendanceCubit(fakeAttendanceRepo),
        );

        await tester.pumpWidget(_wrapWithScreenUtil(const AuthGateScreen()));
        await tester.pumpAndSettle();

        expect(find.byType(MainShellScreen), findsOneWidget);
      },
    );
  });
}
