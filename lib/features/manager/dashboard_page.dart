import 'package:flutter/material.dart';
import 'package:restaurant_app/features/manager/index.dart' as manager;

class ManagerDashboardPage extends StatelessWidget {
  const ManagerDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Panel de Gerente', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.StaffUsersPage()));
              },
              child: const Text('Gestión de Personal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.MenuPage()));
              },
              child: const Text('Gestión de Menú'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.RecipesPage()));
              },
              child: const Text('Gestión de Recetas'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.TablesPage()));
              },
              child: const Text('Gestión de Mesas'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.InventoryPage()));
              },
              child: const Text('Inventario'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const manager.ManagerUsersPage()));
              },
              child: const Text('Usuarios (Gerente)'),
            ),
          ],
        ),
      ),
    );
  }
}
