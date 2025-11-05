import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/entities/order.dart';
import 'package:restaurant_app/domain/usecases/order_usecases.dart';

class CashierDashboardPage extends StatefulWidget {
  const CashierDashboardPage({super.key});

  @override
  State<CashierDashboardPage> createState() => _CashierDashboardPageState();
}

class _CashierDashboardPageState extends State<CashierDashboardPage> {
  late final GetKitchenQueueUseCase _getOrders;
  List<Order> _orders = [];
  String _aiInsight = '';
  bool _loading = true;
  bool _loadingAI = false;

  @override
  void initState() {
    super.initState();
    _getOrders = GetIt.I<GetKitchenQueueUseCase>();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    try {
      final orders = await _getOrders();
      setState(() => _orders = orders);
      _generateAIInsights();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generateAIInsights() async {
    setState(() => _loadingAI = true);
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: AppConstants.geminiApiKey,
      );

      final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
      final readyCount = _orders.where((o) => o.status == AppConstants.statusReady).length;
      final paidCount = _orders.where((o) => o.status == AppConstants.statusPaid).length;
      final totalOrders = _orders.length;

      final prompt = '''
Eres un asistente de gestión de caja para un restaurante. Analiza esta información y proporciona un consejo corto y útil (máximo 2 líneas):

Estadísticas:
- Total de órdenes: $totalOrders
- Pendientes de pago: $pendingCount
- Listas para servir: $readyCount
- Ya pagadas: $paidCount

Proporciona un consejo práctico y accionable para mejorar el flujo de caja. Sé conciso.
''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      if (mounted) {
        setState(() {
          _aiInsight = response.text ?? 'Continúa procesando los pagos de órdenes.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _aiInsight = '💡 Mantente al día con los pagos pendientes.');
      }
    } finally {
      if (mounted) setState(() => _loadingAI = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: const Text('💰 Dashboard Caja')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
    final readyCount = _orders.where((o) => o.status == AppConstants.statusReady).length;
    final paidCount = _orders.where((o) => o.status == AppConstants.statusPaid).length;
    final totalRevenue = _orders
        .where((o) => o.status == AppConstants.statusPaid)
        .fold<double>(0, (sum, o) => sum + ((o.quantity ?? 1) * 50000.0)); // Precio promedio

    return Scaffold(
      appBar: AppBar(
        title: const Text('💰 Dashboard Caja'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tarjeta de resumen principal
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
                      'Resumen de Hoy',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildRevenueMetric(
                          label: 'Ingresos',
                          value: '\$COP ${(totalRevenue / 1000).toStringAsFixed(0)}K',
                          icon: Icons.trending_up,
                        ),
                        _buildRevenueMetric(
                          label: 'Órdenes',
                          value: _orders.length.toString(),
                          icon: Icons.receipt_long,
                        ),
                        _buildRevenueMetric(
                          label: 'Por Pagar',
                          value: pendingCount.toString(),
                          icon: Icons.pending_actions,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // IA Insight
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.smart_toy, color: Color(0xFF10B981), size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'IA Recomendación',
                          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (_loadingAI)
                      const SizedBox(
                        height: 40,
                        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    else
                      Text(
                        _aiInsight,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF1F2937),
                          height: 1.5,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Estadísticas detalladas
              Text(
                'Estadísticas Detalladas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.2,
                children: [
                  _buildStatCard(
                    title: 'Pendientes',
                    count: pendingCount,
                    icon: Icons.hourglass_empty,
                    color: const Color(0xFFF59E0B),
                  ),
                  _buildStatCard(
                    title: 'Listos',
                    count: readyCount,
                    icon: Icons.check_circle,
                    color: const Color(0xFF10B981),
                  ),
                  _buildStatCard(
                    title: 'Pagados',
                    count: paidCount,
                    icon: Icons.paid,
                    color: const Color(0xFF8B5CF6),
                  ),
                  _buildStatCard(
                    title: 'Total',
                    count: _orders.length,
                    icon: Icons.receipt_long,
                    color: const Color(0xFF0F62FE),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Botones de acción rápida
              Text(
                'Acciones Rápidas',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.attach_money),
                  label: const Text('Ir a Facturación'),
                  onPressed: () {
                    // Navegar a la página de facturación
                    Navigator.of(context).pushNamed('/cashier-billing');
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRevenueMetric({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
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
