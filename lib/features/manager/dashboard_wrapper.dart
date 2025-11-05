import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/features/manager/home_page.dart';
import 'package:restaurant_app/features/manager/staff/staff_users_page.dart';
import 'package:restaurant_app/features/manager/menu/menu_page.dart';
import 'package:restaurant_app/features/manager/tables/tables_page.dart';
import 'package:restaurant_app/features/inventory/inventory_page.dart';
import 'package:restaurant_app/features/manager/recipes/recipes_page.dart';
import 'package:restaurant_app/features/manager/users_page.dart';

class ManagerDashboardWrapper extends StatefulWidget {
  const ManagerDashboardWrapper({super.key});

  @override
  State<ManagerDashboardWrapper> createState() => _ManagerDashboardWrapperState();
}

class _ManagerDashboardWrapperState extends State<ManagerDashboardWrapper> {
  int _selectedIndex = 0;

  late final List<Widget> _pages = [
    const ManagerHomePage(),
    const StaffUsersPage(),
    const MenuPage(),
    const TablesPage(),
    _MorePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gerente - Restaurant'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              context.read<AuthBloc>().add(LogoutRequested());
            },
          ),
        ],
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Personal'),
          BottomNavigationBarItem(icon: Icon(Icons.restaurant_menu), label: 'Menú'),
          BottomNavigationBarItem(icon: Icon(Icons.table_restaurant), label: 'Mesas'),
/*           BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'Más'), */
        ],
      ),
    );
  }
}

class _MorePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        ListTile(
          leading: const Icon(Icons.inventory),
          title: const Text('Inventario'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryPage())),
        ),
        ListTile(
          leading: const Icon(Icons.restaurant),
          title: const Text('Recetas'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecipesPage())),
        ),
        ListTile(
          leading: const Icon(Icons.admin_panel_settings),
          title: const Text('Usuarios (Gerente)'),
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ManagerUsersPage())),
        ),
      ],
    );
  }
}
