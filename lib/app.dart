import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/core/themes/app_theme.dart';
import 'package:restaurant_app/core/widgets/loading.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/features/auth/auth_page.dart';
import 'package:restaurant_app/features/dashboard/dashboard_page.dart';
import 'package:restaurant_app/injection_container.dart';



class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Proveemos el AuthBloc usando el 'sl' (Service Locator)
    return BlocProvider(
      create: (_) => sl<AuthBloc>()..add(CheckAuthStatus()), // 2. Disparamos el evento inicial
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme, // Tu tema
        darkTheme: AppTheme.darkTheme, // Tu tema
        themeMode: ThemeMode.system,
        home: const AuthWrapper(), // 3. El Wrapper decide la pantalla
      ),
    );
  }
}

/// Este widget escucha el [AuthBloc] y decide qué página mostrar.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          // Usuario logueado -> va al Dashboard
          return const DashboardPage();
        }
        if (state is Unauthenticated || state is AuthError) {
          // Usuario no logueado o error -> va al Login
          return const AuthPage();
        }
        // Estado AuthInitial o AuthLoading
        // Muestra tu widget de carga personalizado
        return const Scaffold(
          body: LoadingWidget(message: 'Verificando sesión...'),
        );
      },
    );
  }
}