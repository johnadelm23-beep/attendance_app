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
import 'package:attendance_app/features/manager/presentation/ui/screens/work_locations_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/widgets/today_attendance_record_card.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  final List<WorkLocationModel> savedLocations = [];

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
  Future<List<WorkLocationModel>> fetchWorkLocations() async => [
    ...savedLocations,
  ];

  @override
  Future<void> addWorkLocation({
    required String name,
    required String locationUrl,
    String description = '',
    required String managerUid,
  }) async {
    savedLocations.add(
      WorkLocationModel(
        id: 'loc_${savedLocations.length + 1}',
        name: name,
        locationUrl: locationUrl,
        description: description,
        createdBy: managerUid,
        createdAt: DateTime(2026, 12, 9),
      ),
    );
  }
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

    testWidgets('routes authenticated employee to MainShellScreen', (
      tester,
    ) async {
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
    });
  });

  group('Manager WorkLocationsScreen URL form', () {
    testWidgets(
      'validates URL and saves work location with name and description',
      (tester) async {
        final manager = UserModel(
          uid: 'm1',
          name: 'أحمد المدير',
          phone: '01000000000',
          email: 'manager@example.com',
          role: UserRole.manager,
          createdAt: DateTime(2026),
        );
        final repo = _FakeManagerRepo();

        await tester.pumpWidget(
          _wrapWithScreenUtil(
            BlocProvider(
              create: (_) => WorkLocationsCubit(repo)..loadLocations(),
              child: WorkLocationsScreen(manager: manager),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('إضافة موقع'));
        await tester.pumpAndSettle();

        final fields = find.byType(TextFormField);
        await tester.enterText(fields.at(0), 'مشروع القاهرة');
        await tester.enterText(fields.at(1), 'invalid-url');
        await tester.tap(find.text('حفظ الموقع'));
        await tester.pumpAndSettle();

        expect(
          find.text('أدخل رابط خريطة صحيح يبدأ بـ http:// أو https://'),
          findsOneWidget,
        );
        expect(repo.savedLocations, isEmpty);

        await tester.enterText(fields.at(1), 'https://maps.app.goo.gl/example');
        await tester.enterText(fields.at(2), 'البوابة الرئيسية');
        await tester.tap(find.text('حفظ الموقع'));
        await tester.pumpAndSettle();

        expect(repo.savedLocations.length, 1);
        expect(repo.savedLocations.first.name, 'مشروع القاهرة');
        expect(
          repo.savedLocations.first.locationUrl,
          'https://maps.app.goo.gl/example',
        );
        expect(repo.savedLocations.first.description, 'البوابة الرئيسية');
      },
    );
  });

  group('Authorization, Employee Card, and Manager Attendance Card UI', () {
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
      'EmployeeAssignedLocationCard renders empty, valid URL, and invalid URL states',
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

        final assigned = AssignmentModel(
          id: 'a1',
          employeeId: 'e1',
          employeeName: 'سارة',
          locationId: 'loc1',
          locationName: 'مشروع القاهرة',
          locationUrl: 'https://maps.app.goo.gl/example',
          locationDescription: 'التجمع الخامس - بوابة 2',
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
                child: EmployeeAssignedLocationCard(assignment: assigned),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('مشروع القاهرة'), findsOneWidget);
        expect(find.text('التجمع الخامس - بوابة 2'), findsOneWidget);
        expect(find.text('فتح موقع العمل'), findsOneWidget);
        final button = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'فتح موقع العمل'),
        );
        expect(button.onPressed, isNotNull);

        final invalidUrlAssignment = AssignmentModel(
          id: 'a2',
          employeeId: 'e1',
          employeeName: 'سارة',
          locationId: 'loc2',
          locationName: 'مشروع بدون رابط',
          locationUrl: '',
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
                child: EmployeeAssignedLocationCard(
                  assignment: invalidUrlAssignment,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final disabledButton = tester.widget<ElevatedButton>(
          find.widgetWithText(ElevatedButton, 'فتح موقع العمل'),
        );
        expect(disabledButton.onPressed, isNull);
        expect(
          find.text('رابط موقع العمل غير متاح أو غير صالح حالياً.'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'TodayAttendanceRecordCard enables/disables check-in & check-out map actions',
      (tester) async {
        final onlyCheckIn = AttendanceModel(
          id: 'e1_20261209',
          uid: 'e1',
          employeeName: 'خالد أحمد',
          date: DateTime(2026, 12, 9),
          checkIn: DateTime(2026, 12, 9, 9, 0),
          checkInLocation: const GeoPoint(30.044400, 31.235700),
          checkOutLocation: null,
          assignedLocationName: 'مشروع القاهرة',
        );

        await tester.pumpWidget(
          _wrapWithScreenUtil(
            Scaffold(
              body: SingleChildScrollView(
                child: TodayAttendanceRecordCard(record: onlyCheckIn),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('خالد أحمد'), findsOneWidget);
        expect(find.text('مشروع القاهرة'), findsOneWidget);
        expect(find.text('30.044400, 31.235700'), findsOneWidget);
        expect(find.text('موقع الانصراف غير متوفر'), findsOneWidget);

        final checkInBtn = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'فتح موقع الحضور'),
        );
        final checkOutBtn = tester.widget<OutlinedButton>(
          find.widgetWithText(OutlinedButton, 'فتح موقع الانصراف'),
        );
        expect(checkInBtn.onPressed, isNotNull);
        expect(checkOutBtn.onPressed, isNull);
      },
    );
  });
}
