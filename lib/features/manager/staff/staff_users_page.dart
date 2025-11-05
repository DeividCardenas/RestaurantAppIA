import 'package:flutter/material.dart';
import 'package:restaurant_app/injection_container.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/domain/usecases/manager_user_usecases.dart';
import 'package:restaurant_app/domain/entities/user.dart' as domain_user;
import 'package:restaurant_app/core/utils/validators.dart';

class StaffUsersPage extends StatefulWidget {
  const StaffUsersPage({super.key});

  @override
  State<StaffUsersPage> createState() => _StaffUsersPageState();
}

class _StaffUsersPageState extends State<StaffUsersPage> {
  GetAllUsersUseCase? _getAll;
  UpdateUserUseCase? _update;
  DeleteUserUseCase? _delete;
  CreateUserUseCase? _create;

  late Future<List<domain_user.User>> _future;
  String _searchQuery = '';
  String _filterRole = 'all'; // all, gerente, cocinero, mesero, caja

  @override
  void initState() {
    super.initState();
    try {
      _getAll = sl<GetAllUsersUseCase>();
      _update = sl<UpdateUserUseCase>();
      _delete = sl<DeleteUserUseCase>();
      _create = sl<CreateUserUseCase>();
      _future = _getAll!.call();
    } catch (e) {
      print('DI lookup failed in StaffUsersPage.initState: $e');
      _future = Future.value(<domain_user.User>[]);
    }
  }

  Future<void> _refresh() async {
    // Reasigna el Future SINCRÓNICAMENTE
    setState(() {
      _future = _getAll?.call() ?? Future.value(<domain_user.User>[]);
    });
    // Espera a que el Future se complete
    await _future;
  }

  List<domain_user.User> _getFilteredUsers(List<domain_user.User> allUsers) {
    var filtered = allUsers;
    
    // Filter by role
    if (_filterRole != 'all') {
      filtered = filtered.where((u) => u.role == _filterRole).toList();
    }
    
    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((u) => u.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
    }
    
    return filtered;
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'gerente':
        return const Color(0xFF8B5CF6); // Purple
      case 'cocinero':
        return const Color(0xFFDC2626); // Red
      case 'mesero':
        return const Color(0xFF0F62FE); // Blue
      case 'caja':
        return const Color(0xFFF59E0B); // Amber
      default:
        return const Color(0xFF6B7280); // Gray
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'gerente':
        return Icons.manage_accounts;
      case 'cocinero':
        return Icons.kitchen;
      case 'mesero':
        return Icons.restaurant;
      case 'caja':
        return Icons.point_of_sale;
      default:
        return Icons.person;
    }
  }

  Future<void> _showCreateDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    String selectedRole = 'mesero';

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Crear Nuevo Usuario'),
        content: SizedBox(
          width: 300,
          child: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Nombre',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    validator: (v) => Validators.validateRequired(v, 'Nombre'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: emailCtrl,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.validateEmail,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: passwordCtrl,
                    decoration: InputDecoration(
                      labelText: 'Contrasena',
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    obscureText: true,
                    validator: Validators.validatePassword,
                  ),
                  const SizedBox(height: 16),
                  StatefulBuilder(
                    builder: (context, setState) => DropdownButtonFormField<String>(
                      initialValue: selectedRole,
                      items: const [
                        DropdownMenuItem(value: 'gerente', child: Text('Gerente')),
                        DropdownMenuItem(value: 'cocinero', child: Text('Cocinero')),
                        DropdownMenuItem(value: 'mesero', child: Text('Mesero')),
                        DropdownMenuItem(value: 'caja', child: Text('Caja')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => selectedRole = value);
                        }
                      },
                      decoration: InputDecoration(
                        labelText: 'Rol',
                        prefixIcon: const Icon(Icons.badge),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState?.validate() ?? false) {
                Navigator.of(ctx).pop({
                  'name': nameCtrl.text.trim(),
                  'email': emailCtrl.text.trim(),
                  'password': passwordCtrl.text.trim(),
                  'role': selectedRole,
                });
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );

    if (result != null) {
      if (_create == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error: Funcionalidad no disponible')),
        );
      } else {
        try {
          // El ID será generado automáticamente por Supabase Auth
          await _create!.call(
            id: '', // Se ignorará y usará el UUID de Supabase
            name: result['name']!,
            email: result['email']!,
            password: result['password']!,
            role: result['role']!,
          );
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Usuario creado exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          await _refresh();
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  Future<void> _showEditDialog(domain_user.User user) async {
    final nameCtrl = TextEditingController(text: user.name);
    final roleCtrl = TextEditingController(text: user.role);
    
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('✏️ Editar Usuario'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: roleCtrl.text,
                items: const [
                  DropdownMenuItem(value: 'gerente', child: Text('👔 Gerente')),
                  DropdownMenuItem(value: 'cocinero', child: Text('👨‍🍳 Cocinero')),
                  DropdownMenuItem(value: 'mesero', child: Text('🧑‍💼 Mesero')),
                  DropdownMenuItem(value: 'caja', child: Text('💳 Caja')),
                ],
                onChanged: (value) {
                  if (value != null) roleCtrl.text = value;
                },
                decoration: InputDecoration(
                  labelText: 'Rol',
                  prefixIcon: const Icon(Icons.badge),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop({
              'name': nameCtrl.text,
              'role': roleCtrl.text
            }),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    
    if (result != null) {
      if (_update == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Error: Funcionalidad no disponible')),
        );
      } else {
        try {
          await _update!.call(id: user.id, name: result['name'], role: result['role']);
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Usuario actualizado exitosamente')),
          );
          await _refresh();
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Error: $e')),
          );
        }
      }
    }
  }

  Future<void> _showDeleteDialog(domain_user.User user) async {
    // Proteger al Admin Prueba
    if (user.name.toLowerCase() == 'admin prueba') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('🔒 No puedes eliminar al usuario Admin Prueba (usuario del sistema)'),
          backgroundColor: Color(0xFFDC2626),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('⚠️ Confirmar Eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar a ${user.name}?\n\nEsta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
            ),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      if (_delete == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Error: Funcionalidad no disponible')),
        );
      } else {
        try {
          // Hacer la operación async FUERA de setState
          await _delete!.call(user.id);
          
          // Verificar si el widget aún está en el árbol
          if (!mounted) return;
          
          // Ahora mostrar mensaje
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('✅ Usuario eliminado exitosamente')),
          );
          
          // Luego refrescar
          await _refresh();
        } catch (e) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Error: $e')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('👥 Gestión de Personal'),
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF0F62FE),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Agregar Usuario'),
        backgroundColor: const Color(0xFF0F62FE),
      ),
      body: FutureBuilder<List<domain_user.User>>(
        future: _future,
        builder: (context, snapshot) {
          final authState = context.read<AuthBloc>().state;
          if (authState is! Authenticated || !authState.user.isManager) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text('Acceso denegado'),
                  SizedBox(height: 8),
                  Text('Solo Gerentes pueden acceder'),
                ],
              ),
            );
          }
          
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _refresh,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          
          final allUsers = snapshot.data ?? <domain_user.User>[];
          final filteredUsers = _getFilteredUsers(allUsers);
          
          return Column(
            children: [
              // Header with stats
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF0F62FE).withOpacity(0.9),
                      const Color(0xFF0847B6).withOpacity(0.9),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Total de Usuarios',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              allUsers.length.toString(),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Mostrando',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Colors.white70,
                              ),
                            ),
                            Text(
                              filteredUsers.length.toString(),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF86EFAC),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Search and filters
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search field
                    TextField(
                      onChanged: (value) {
                        setState(() => _searchQuery = value);
                      },
                      decoration: InputDecoration(
                        hintText: 'Buscar usuario...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    
                    // Role filters
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('Todos', 'all'),
                          const SizedBox(width: 8),
                          _buildFilterChip('👔 Gerente', 'gerente'),
                          const SizedBox(width: 8),
                          _buildFilterChip('👨‍🍳 Cocinero', 'cocinero'),
                          const SizedBox(width: 8),
                          _buildFilterChip('🧑‍💼 Mesero', 'mesero'),
                          const SizedBox(width: 8),
                          _buildFilterChip('💳 Caja', 'caja'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              // User list
              Expanded(
                child: filteredUsers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 64,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            const Text('No hay usuarios'),
                            const SizedBox(height: 8),
                            Text(
                              _searchQuery.isNotEmpty
                                  ? 'No hay resultados para "$_searchQuery"'
                                  : 'Agrega usuarios para comenzar',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _refresh,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredUsers.length,
                          itemBuilder: (context, i) {
                            final user = filteredUsers[i];
                            final roleColor = _getRoleColor(user.role);
                            final roleIcon = _getRoleIcon(user.role);
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: roleColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(roleIcon, color: roleColor),
                                ),
                                title: Text(
                                  user.name,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Container(
                                  margin: const EdgeInsets.only(top: 4),
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: roleColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    user.role.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: roleColor,
                                    ),
                                  ),
                                ),
                                trailing: SizedBox(
                                  width: 100,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        color: const Color(0xFF0F62FE),
                                        tooltip: 'Editar',
                                        onPressed: () => _showEditDialog(user),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.delete),
                                        color: user.name.toLowerCase() == 'admin prueba'
                                            ? Colors.grey.withOpacity(0.5)
                                            : const Color(0xFFDC2626),
                                        tooltip: user.name.toLowerCase() == 'admin prueba'
                                            ? 'No se puede eliminar'
                                            : 'Eliminar',
                                        onPressed: user.name.toLowerCase() == 'admin prueba'
                                            ? null
                                            : () => _showDeleteDialog(user),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filterRole == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) {
        setState(() => _filterRole = value);
      },
      backgroundColor: Colors.white,
      selectedColor: const Color(0xFF0F62FE).withOpacity(0.1),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF0F62FE) : const Color(0xFF6B7280),
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(
        color: isSelected ? const Color(0xFF0F62FE) : const Color(0xFFE5E7EB),
      ),
    );
  }
}
