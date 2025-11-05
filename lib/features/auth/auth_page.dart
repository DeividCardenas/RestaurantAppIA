import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/core/utils/extensions.dart';
import 'package:restaurant_app/core/widgets/dialogs.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/features/auth/login_form.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            // Show error in console and UI
            print('🔴 Auth Error in UI: ${state.message}');
            // SnackBar for immediate feedback
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Login falló: ${state.message}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
            // Usamos tu widget de diálogo personalizado
            CustomDialogs.showErrorDialog(
              context: context,
              title: 'Error de Autenticación',
              message: state.message,
            );
          }
          // No necesitamos navegar en el 'listener' porque
          // el 'AuthWrapper' en app.dart ya se encarga de eso.
        },
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.restaurant_menu,
                  size: 64,
                  color: context.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Bienvenido a',
                  style: context.textTheme.titleLarge,
                ),
                Text(
                  AppConstants.appName,
                  style: context.textTheme.headlineSmall,
                ),
                const SizedBox(height: 48),
                // Solo mostrar login, registro es solo para gerentes
                const LoginForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}