import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/usecases/order_usecases.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;

class WaiterDashboard extends StatefulWidget {
  const WaiterDashboard({super.key});

  @override
  State<WaiterDashboard> createState() => _WaiterDashboardState();
}

class _WaiterDashboardState extends State<WaiterDashboard> {
  late final GetMyOrdersUseCase _getMyOrders;
  late final GetAllTablesUseCase _getTables;
  late final GenerativeModel _aiModel;

  List<domain.Order> _orders = [];
  List<DiningTable> _tables = [];
  String _aiRecommendation = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getMyOrders = GetIt.I<GetMyOrdersUseCase>();
    _getTables = GetIt.I<GetAllTablesUseCase>();
    _aiModel = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConstants.geminiApiKey,
    );
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final orders = await _getMyOrders(createdBy: '');
      final tables = await _getTables();
      
      setState(() {
        _orders = orders;
        _tables = tables;
      });

      await _generateAIRecommendation();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando datos: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generateAIRecommendation() async {
    try {
      final occupiedTables = _tables.where((t) => t.status == 'ocupada').length;
      final totalOrders = _orders.length;
      final pendingOrders = _orders.where((o) => o.status == AppConstants.statusPending).length;
      final readyOrders = _orders.where((o) => o.status == AppConstants.statusReady).length;

      final prompt = '''
Eres un asistente experto para meseros de restaurantes. 
Mesas ocupadas: $occupiedTables
Total de pedidos: $totalOrders
Pedidos pendientes: $pendingOrders
Pedidos listos: $readyOrders

Proporciona UNA sola recomendación práctica y concisa (máximo 2 líneas) para optimizar el servicio en este momento. 
Sé directo y motivador. Responde en español.
      ''';

      final content = [Content.text(prompt)];
      final response = await _aiModel.generateContent(content);
      
      if (response.text != null) {
        setState(() => _aiRecommendation = response.text!);
      }
    } catch (e) {
      setState(() => _aiRecommendation = 
        '💡 Mantén el ritmo: Entrega los pedidos listos y toma nuevos pedidos con agilidad.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final occupiedTables = _tables.where((t) => t.status == 'ocupada').length;
    final freeTables = _tables.where((t) => t.status == 'libre').length;
    final pendingOrders = _orders.where((o) => o.status == AppConstants.statusPending).length;
    final readyOrders = _orders.where((o) => o.status == AppConstants.statusReady).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Mi Servicio'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => _loading = true);
              _loadData();
            },
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Sección de Estadísticas
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Estado del Servicio',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 12),
                        // Cards de estadísticas
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'Mesas Ocupadas',
                                count: occupiedTables,
                                total: _tables.length,
                                color: const Color(0xFF0F62FE),
                                icon: Icons.table_bar,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                title: 'Mesas Libres',
                                count: freeTables,
                                total: _tables.length,
                                color: const Color(0xFF10B981),
                                icon: Icons.check_circle,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildStatCard(
                                title: 'Pendientes',
                                count: pendingOrders,
                                color: const Color(0xFFF59E0B),
                                icon: Icons.hourglass_empty,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildStatCard(
                                title: 'Listos',
                                count: readyOrders,
                                color: const Color(0xFF10B981),
                                icon: Icons.check,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Sección de Recomendación IA
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0F9FF),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF0F62FE).withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF0F62FE).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(
                                  Icons.lightbulb_outline,
                                  color: Color(0xFF0F62FE),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Text(
                                'Asistente IA',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F62FE),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _aiRecommendation.isEmpty
                                ? '⏳ Generando recomendación...'
                                : _aiRecommendation,
                            style: const TextStyle(
                              fontSize: 13,
                              color: Color(0xFF111827),
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Sección de Acciones Rápidas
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
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.receipt_long,
                                label: 'Pedidos',
                                onTap: () => Navigator.pushNamed(context, '/waiter/orders'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.table_bar,
                                label: 'Mesas',
                                onTap: () => Navigator.pushNamed(context, '/waiter/tables'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.menu_book,
                                label: 'Menú',
                                onTap: () => Navigator.pushNamed(context, '/waiter/menu'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildActionButton(
                                icon: Icons.event_note,
                                label: 'Reservaciones',
                                onTap: () => Navigator.pushNamed(context, '/waiter/reservations'),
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
    int? total,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 20),
              if (total != null)
                Text(
                  '$count/$total',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                )
              else
                Text(
                  count.toString(),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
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
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFFFFFFF),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF6B7280).withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFF0F62FE), size: 28),
              const SizedBox(height: 8),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      color: const Color(0xFF0F62FE),
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
