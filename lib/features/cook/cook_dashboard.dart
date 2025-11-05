import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/core/themes/colors.dart';
import 'package:restaurant_app/domain/usecases/order_usecases.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;

class CookDashboard extends StatefulWidget {
  const CookDashboard({super.key});

  @override
  State<CookDashboard> createState() => _CookDashboardState();
}

class _CookDashboardState extends State<CookDashboard> {
  late final GetKitchenQueueUseCase _getQueue;
  List<domain.Order> _orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getQueue = GetIt.I<GetKitchenQueueUseCase>();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      // Incluir pendiente, en preparación y listo para mostrar estadísticas completas
      final orders = await _getQueue(statuses: [
        AppConstants.statusPending,
        AppConstants.statusInProgress,
        AppConstants.statusReady,
      ]);
      setState(() {
        _orders = orders;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
    final inProgressCount = _orders.where((o) => o.status == AppConstants.statusInProgress).length;
    final readyCount = _orders.where((o) => o.status == AppConstants.statusReady).length;
    final totalOrders = _orders.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🍳 Cocina'),
        centerTitle: true,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Estadísticas principales (3 cards)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estado Actual',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            // Card Pendientes
                            Expanded(
                              child: _buildStatCard(
                                title: 'Pendientes',
                                count: pendingCount,
                                color: AppColors.warning,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Card En Preparación
                            Expanded(
                              child: _buildStatCard(
                                title: 'En Prep',
                                count: inProgressCount,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Card Listos
                            Expanded(
                              child: _buildStatCard(
                                title: 'Listos',
                                count: readyCount,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Total de órdenes
                  if (totalOrders > 0)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total de Órdenes',
                                    style: Theme.of(context).textTheme.bodyMedium,
                                  ),
                                  Text(
                                    '$totalOrders',
                                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                          color: AppColors.primary,
                                        ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.shopping_bag,
                                  color: AppColors.primary,
                                  size: 32,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                  // Acciones Rápidas
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Acciones Rápidas',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        // Botón grande a KDS
                        SizedBox(
                          width: double.infinity,
                          height: 60,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamed(context, '/cook/kds');
                            },
                            icon: const Icon(Icons.restaurant),
                            label: const Text('Ir a KDS'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Otros botones
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.history,
                                label: 'Historial',
                                onTap: () {
                                  Navigator.pushNamed(context, '/cook/kds');
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.settings,
                                label: 'Configuración',
                                onTap: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Configuración próximamente'),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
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
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.muted,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.muted.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary, size: 24),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: AppColors.primary,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
