import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/usecases/order_usecases.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';
import 'package:restaurant_app/features/manager/dashboard_wrapper.dart';
import 'package:restaurant_app/features/cook/index.dart' as cook;
import 'package:restaurant_app/features/waiter/index.dart' as waiter;
import 'package:restaurant_app/features/cashier/index.dart' as cashier;

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Leemos el usuario desde el estado del BLoC
    // Hacemos 'watch' para que se actualice si cambia
    final user = (context.watch<AuthBloc>().state as Authenticated).user;

    // El gerente ahora usa el wrapper con bottom navigation
    if (user.isManager) {
      return const ManagerDashboardWrapper();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              // Disparamos el evento de Logout
              context.read<AuthBloc>().add(LogoutRequested());
            },
          ),
        ],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('¡Bienvenido, ${user.name}!', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: 4),
                    Text('Rol: ${user.role}', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              if (user.isCook)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Botón principal a KDS
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const cook.KdsPage())),
                            icon: const Icon(Icons.restaurant),
                            label: const Text('Ir a KDS'),
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Sección de estadísticas
                        Text(
                          'Estado Actual',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        const _CookStatsCards(),
                      ],
                    ),
                  ),
                )
              else if (user.isWaiter)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Tarjeta de bienvenida mejorada
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF0F62FE).withOpacity(0.9),
                                const Color(0xFF0847B6).withOpacity(0.9),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '📊 Estado del Servicio',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              const _WaiterStatsCards(),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        // Grid de opciones principales
                        GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.2,
                          children: [
                            _WaiterActionCard(
                              icon: Icons.receipt_long,
                              label: 'Mis Pedidos',
                              color: const Color(0xFF0F62FE),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const waiter.WaiterOrdersPage())),
                            ),
                            _WaiterActionCard(
                              icon: Icons.table_bar,
                              label: 'Mesas',
                              color: const Color(0xFF10B981),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const waiter.WaiterTablesViewPage())),
                            ),
                            _WaiterActionCard(
                              icon: Icons.menu_book,
                              label: 'Menú',
                              color: const Color(0xFFF59E0B),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const waiter.WaiterMenuViewPage())),
                            ),
                            _WaiterActionCard(
                              icon: Icons.event_note,
                              label: 'Reservaciones',
                              color: const Color(0xFFEC4899),
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const waiter.WaiterReservationsPage())),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        // Sección de consejos
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F62FE).withOpacity(0.08),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF0F62FE).withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.lightbulb, color: Color(0xFFF59E0B), size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Consejo del Día',
                                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '💡 Revisa los pedidos pendientes regularmente y comunica los tiempos estimados a los clientes.',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (user.isCashier)
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        // Dashboard principal de caja
                        const CashierDashboardPreview(),
                        const SizedBox(height: 24),
                        // Grid de opciones rápidas
                        GridView.count(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 3,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _ManagerCard(
                              icon: Icons.point_of_sale,
                              label: 'Facturación',
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const cashier.CashierBillingPage())),
                            ),
                            _ManagerCard(
                              icon: Icons.inventory_2,
                              label: 'Inventario',
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const cashier.CashierInventoryPage())),
                            ),
                            _ManagerCard(
                              icon: Icons.table_bar,
                              label: 'Mesas',
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const cashier.CashierTablesPage())),
                            ),
                            _ManagerCard(
                              icon: Icons.event_note,
                              label: 'Reservaciones',
                              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const cashier.CashierReservationsPage())),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                )
              else
                const SizedBox.shrink(),
            ],
          ),
        ),
      ),
    );
  }
}

class _CookStatsCards extends StatefulWidget {
  const _CookStatsCards();

  @override
  State<_CookStatsCards> createState() => _CookStatsCardsState();
}

class _CookStatsCardsState extends State<_CookStatsCards> {
  late final GetKitchenQueueUseCase _getQueue;
  List<dynamic> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getQueue = GetIt.I<GetKitchenQueueUseCase>();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final orders = await _getQueue();
      if (mounted) {
        setState(() {
          _orders = orders;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 100,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
    final inProgressCount = _orders.where((o) => o.status == AppConstants.statusInProgress).length;
    final readyCount = _orders.where((o) => o.status == AppConstants.statusReady).length;

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            title: 'Pendientes',
            count: pendingCount,
            color: const Color(0xFFF59E0B),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'En Prep',
            count: inProgressCount,
            color: const Color(0xFF0F62FE),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            title: 'Listos',
            count: readyCount,
            color: const Color(0xFF10B981),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
          ),
        ],
      ),
    );
  }
}

class _ManagerCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ManagerCard({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.primary,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(label, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white))),
            ],
          ),
        ),
      ),
    );
  }
}

class _WaiterStatsCards extends StatefulWidget {
  const _WaiterStatsCards();

  @override
  State<_WaiterStatsCards> createState() => _WaiterStatsCardsState();
}

class _WaiterStatsCardsState extends State<_WaiterStatsCards> {
  late final GetMyOrdersUseCase _getMyOrders;
  int _pendingOrders = 0;
  int _readyOrders = 0;
  int _deliveredOrders = 0;
  bool _loading = true;

  String get _userId => (context.read<AuthBloc>().state as Authenticated).user.id;

  @override
  void initState() {
    super.initState();
    _getMyOrders = GetIt.I<GetMyOrdersUseCase>();
    _loadStats();
  }

  Future<void> _loadStats() async {
    try {
      final orders = await _getMyOrders(createdBy: _userId);
      
      if (mounted) {
        setState(() {
          _pendingOrders = orders.where((o) => o.status == 'pendiente').length;
          _readyOrders = orders.where((o) => o.status == 'listo').length;
          _deliveredOrders = orders.where((o) => o.status == 'entregado').length;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const SizedBox(
        height: 80,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(
          count: _pendingOrders,
          label: 'Pendientes',
          icon: Icons.hourglass_empty,
          color: Colors.white,
        ),
        _buildStatItem(
          count: _readyOrders,
          label: 'Listos',
          icon: Icons.check_circle,
          color: Colors.white,
        ),
        _buildStatItem(
          count: _deliveredOrders,
          label: 'Entregados',
          icon: Icons.done_all,
          color: Colors.white,
        ),
      ],
    );
  }

  Widget _buildStatItem({
    required int count,
    required String label,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          count.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}

class _WaiterActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _WaiterActionCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CashierDashboardPreview extends StatelessWidget {
  const CashierDashboardPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF8B5CF6).withOpacity(0.9),
            const Color(0xFF6366F1).withOpacity(0.9),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '💳 Resumen de Caja',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ingresos Hoy',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '\$0',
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
                    'Transacciones',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                  Text(
                    '0',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF86EFAC),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Accede al panel completo para ver análisis detallados y recomendaciones IA',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}