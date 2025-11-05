// Este archivo ya no se utiliza.
// El registro de usuarios ahora se realiza exclusivamente desde la
// pagina de Gestion de Personal (staff_users_page.dart) por el gerente.
//
// Mantenido solo por compatibilidad, pero puede ser eliminado en el futuro.

/*
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/core/utils/validators.dart';
import 'package:restaurant_app/core/widgets/buttons.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key});

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String _selectedRole = AppConstants.roleWaiter;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitRegister() {
    if (_formKey.currentState?.validate() ?? false) {
      // RegisterRequested ya no existe en AuthBloc
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Nombre'),
            validator: (v) => Validators.validateRequired(v, 'Nombre'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _emailController,
            decoration: const InputDecoration(labelText: 'Email'),
            keyboardType: TextInputType.emailAddress,
            validator: Validators.validateEmail,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _passwordController,
            decoration: const InputDecoration(labelText: 'Contraseña'),
            obscureText: true,
            validator: Validators.validatePassword,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _selectedRole,
            items: const [
              DropdownMenuItem(value: AppConstants.roleCook, child: Text('Cocinero')),
              DropdownMenuItem(value: AppConstants.roleWaiter, child: Text('Mesero')),
              DropdownMenuItem(value: AppConstants.roleCashier, child: Text('Caja')),
            ],
            onChanged: (v) => setState(() => _selectedRole = v ?? AppConstants.roleWaiter),
            decoration: const InputDecoration(labelText: 'Rol'),
          ),
          const SizedBox(height: 20),
          BlocBuilder<AuthBloc, AuthState>(builder: (context, state) {
            final isLoading = state is AuthLoading;
            return PrimaryButton(
              text: 'Registrar',
              isLoading: isLoading,
              onPressed: isLoading ? null : _submitRegister,
            );
          }),
        ],
      ),
    );
  }
}
*/
