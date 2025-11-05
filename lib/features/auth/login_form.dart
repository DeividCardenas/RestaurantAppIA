import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/core/utils/validators.dart';
import 'package:restaurant_app/core/widgets/buttons.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscureText = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    // 1. Validar el formulario
    if (_formKey.currentState?.validate() ?? false) {
      // 2. Disparar el evento al BLoC
      context.read<AuthBloc>().add(
        LoginRequested(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          // --- CAMPO DE EMAIL ---
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail, // Usando tu validador
          ),
          const SizedBox(height: 16),

          // --- CAMPO DE CONTRASEÑA ---
          TextFormField(
            controller: _passwordController,
            obscureText: _obscureText,
            decoration: InputDecoration(
              labelText: 'Contraseña',
              prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () {
                  setState(() => _obscureText = !_obscureText);
                },
              ),
            ),
            validator: Validators.validatePassword, // Usando tu validador
            onFieldSubmitted: (_) => _submitLogin(), // Permite enviar con 'Enter'
          ),
          const SizedBox(height: 32),

          // --- BOTÓN DE LOGIN ---
          // Escucha el estado del BLoC para mostrar el 'loading'
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return PrimaryButton( // Usando tu botón
                text: 'Iniciar Sesión',
                isLoading: isLoading,
                onPressed: isLoading ? null : _submitLogin,
              );
            },
          ),
        ],
      ),
    );
  }
}