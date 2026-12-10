import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/core/widgets/state_feedback_widgets.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/account_screen.dart';
import 'package:attendance_app/features/manager/presentation/cubit/manager_dashboard_cubit.dart';
import 'package:attendance_app/features/manager/presentation/cubit/work_locations_cubit.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/employees_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/manager_dashboard_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/work_locations_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ManagerHomeScreen extends StatefulWidget {
  const ManagerHomeScreen({super.key, required this.user});

  final UserModel user;

  @override
  State<ManagerHomeScreen> createState() => _ManagerHomeScreenState();
}

class _ManagerHomeScreenState extends State<ManagerHomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    if (!widget.user.isManager) {
      return const Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: AppErrorView(message: 'غير مصرح لك بالوصول إلى لوحة المدير.'),
        ),
      );
    }

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => getIt<ManagerDashboardCubit>()..loadDashboard(),
        ),
        BlocProvider(
          create: (_) => getIt<WorkLocationsCubit>()..loadLocations(),
        ),
      ],
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          body: IndexedStack(
            index: _selectedIndex,
            children: [
              ManagerDashboardScreen(manager: widget.user),
              EmployeesScreen(manager: widget.user),
              WorkLocationsScreen(manager: widget.user),
              AccountScreen(user: widget.user),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              backgroundColor: AppColors.surface,
              indicatorColor: AppColors.primaryLight,
              elevation: 0,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard_rounded),
                  label: 'لوحة التحكم',
                ),
                NavigationDestination(
                  icon: Icon(Icons.groups_outlined),
                  selectedIcon: Icon(Icons.groups_rounded),
                  label: 'الموظفون',
                ),
                NavigationDestination(
                  icon: Icon(Icons.location_on_outlined),
                  selectedIcon: Icon(Icons.location_on_rounded),
                  label: 'مواقع العمل',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'حسابي',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
