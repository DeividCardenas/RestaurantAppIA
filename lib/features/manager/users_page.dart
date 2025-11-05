import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/domain/usecases/manager_user_usecases.dart';
import 'package:restaurant_app/domain/entities/user.dart' as domain_user;
import 'package:restaurant_app/injection_container.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';

class ManagerUsersPage extends StatefulWidget {
  const ManagerUsersPage({super.key});

  @override
  State<ManagerUsersPage> createState() => _ManagerUsersPageState();
}

class _ManagerUsersPageState extends State<ManagerUsersPage> {
  final _getAll = sl<GetAllUsersUseCase>();
  final _create = sl<CreateUserUseCase>();
  final _update = sl<UpdateUserUseCase>();
  final _delete = sl<DeleteUserUseCase>();

  late Future<List<domain_user.User>> _usersFuture;

  @override
  void initState() {
    super.initState();
    _usersFuture = _getAll.call();
  }

  Future<void> _refresh() async {
    setState(() => _usersFuture = _getAll.call());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gestión de Personal')),
      body: FutureBuilder<List<domain_user.User>>(
        future: _usersFuture,
        builder: (context, snapshot) {
          final authState = context.read<AuthBloc>().state;
          if (authState is! Authenticated || !authState.user.isManager) {
            return const Center(child: Text('Acceso denegado. Solo Gerentes.'));
          }
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final users = snapshot.data ?? <domain_user.User>[];
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, i) {
                final u = users[i];
                return ListTile(
                  title: Text(u.name),
                  subtitle: Text(u.role),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          // abrir diálogo de edición simple
                          final res = await showDialog<Map<String, String>>(context: context, builder: (ctx) {
                            final nameCtrl = TextEditingController(text: u.name);
                            final roleCtrl = TextEditingController(text: u.role);
                            return AlertDialog(
                              title: const Text('Editar usuario'),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
                                  TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Rol')),
                                ],
                              ),
                              actions: [
                                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
                                TextButton(onPressed: () => Navigator.of(ctx).pop({'name': nameCtrl.text, 'role': roleCtrl.text}), child: const Text('Guardar')),
                              ],
                            );
                          });
                          if (res != null) {
                            await _update.call(id: u.id, name: res['name'], role: res['role']);
                            await _refresh();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () async {
                          final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
                            title: const Text('Confirmar'),
                            content: Text('Eliminar a ${u.name}?'),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No')),
                              TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sí')),
                            ],
                          ));
                          if (ok == true) {
                            await _delete.call(u.id);
                            await _refresh();
                          }
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final res = await showDialog<Map<String, String>>(context: context, builder: (ctx) {
            final idCtrl = TextEditingController();
            final nameCtrl = TextEditingController();
            final emailCtrl = TextEditingController();
            final passwordCtrl = TextEditingController();
            final roleCtrl = TextEditingController();
            return AlertDialog(
              title: const Text('Crear usuario'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: idCtrl, decoration: const InputDecoration(labelText: 'ID (auth id)')),
                  TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nombre')),
                  TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email')),
                  TextField(controller: passwordCtrl, decoration: const InputDecoration(labelText: 'Contraseña')),
                  TextField(controller: roleCtrl, decoration: const InputDecoration(labelText: 'Rol')),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
                TextButton(
                  onPressed: () => Navigator.of(ctx).pop({
                    'id': idCtrl.text,
                    'name': nameCtrl.text,
                    'email': emailCtrl.text,
                    'password': passwordCtrl.text,
                    'role': roleCtrl.text
                  }),
                  child: const Text('Crear'),
                ),
              ],
            );
          });
          if (res != null) {
            await _create.call(
              id: res['id']!,
              name: res['name']!,
              email: res['email']!,
              password: res['password']!,
              role: res['role']!,
            );
            await _refresh();
          }
        },
      ),
    );
  }
}
