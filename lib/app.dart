import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/core/theme/app_colors.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/login_screen.dart';
import 'package:attendance_app/features/employee/presentation/ui/screens/employee_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'AppFont',
        scaffoldBackgroundColor: AppColors.backgroundColor,
      ),
      home: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        
        child: BlocProvider(
          create: (context) => getIt<AuthCubit>(),
          child: LoginScreen(),
        ),
      ),
    );
  }
}
