import 'package:attendance_app/core/di/service_locator.dart';
import 'package:attendance_app/features/auth/data/model/user_model.dart';
import 'package:attendance_app/features/auth/presentation/cubit/cubit/auth_cubit.dart';
import 'package:attendance_app/features/auth/presentation/ui/screens/login_screen.dart';
import 'package:attendance_app/features/main%20shell/presentation/ui/screens/main_shell/main_shell_screen.dart';
import 'package:attendance_app/features/manager/presentation/ui/screens/manager_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RoleRouter {
  RoleRouter._();

  static Widget buildHomeForUser(UserModel user) {
    if (user.isManager) {
      return ManagerHomeScreen(user: user);
    }
    return MainShellScreen(user: user);
  }

  static void navigateToRoleHome(BuildContext context, UserModel user) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => buildHomeForUser(user)),
      (_) => false,
    );
  }

  static void navigateToLogin(BuildContext context) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (_) => getIt<AuthCubit>(),
          child: const LoginScreen(),
        ),
      ),
      (_) => false,
    );
  }
}
