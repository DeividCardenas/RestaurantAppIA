import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;
import 'package:restaurant_app/domain/usecases/order_usecases.dart';

class CashierBillingPage extends StatefulWidget {
  const CashierBillingPage({super.key});

  @override
  State<CashierBillingPage> createState() => _CashierBillingPageState();
}

class _CashierBillingPageState extends State<CashierBillingPage> {
  late final GetKitchenQueueUseCase _getOrders;
  late final UpdateOrderStatusUseCase _updateStatus;
  List<domain.Order> _orders = [];
  bool _loading = false;
  String _filter = 'pending_payment'; // all, pending_payment, paid
  String _aiPaymentTip = '';
  bool _loadingAI = false;

  @override
  void initState() {
    super.initState();
    _getOrders = GetIt.I<GetKitchenQueueUseCase>();
    _updateStatus = GetIt.I<UpdateOrderStatusUseCase>();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // Get ALL orders including delivered and paid, not just pending
      final all = await _getOrders(
        statuses: [
          AppConstants.statusPending,
          AppConstants.statusInProgress,
          AppConstants.statusReady,
          AppConstants.statusDelivered,
          AppConstants.statusPaid,
        ],
      );

      setState(() {
        _orders = all;
      });
      _generatePaymentTip();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error cargando pedidos: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generatePaymentTip() async {
    setState(() => _loadingAI = true);
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: AppConstants.geminiApiKey,
      );

      final pendingPayment = _orders.where((o) => o.status != AppConstants.statusPaid).length;
      final totalOrders = _orders.length;

      final prompt = '''
Eres un asistente de caja de restaurante. Da un consejo muy corto (máximo 1 línea) y práctico sobre:
- Total de órdenes: $totalOrders
- Pendientes de pago: $pendingPayment

Consejo para optimizar el proceso de pago:
''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);
      
      if (mounted) {
        setState(() {
          _aiPaymentTip = response.text ?? 'Prioriza cobrar los pagos pendientes.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _aiPaymentTip = '💳 Cobra primero los pagos más antiguos.');
      }
    } finally {
      if (mounted) setState(() => _loadingAI = false);
    }
  }

  List<domain.Order> get _activeOrders {
    // Solo pedidos que NO han sido pagados (pendientes de cobro)
    return _orders.where((o) => o.status != AppConstants.statusPaid).toList();
  }

  List<domain.Order> get _historyOrders {
    // Solo pedidos pagados (historial)
    return _orders.where((o) => o.status == AppConstants.statusPaid).toList();
  }

  List<domain.Order> get _filteredOrders {
    if (_filter == 'pending_payment') {
      return _activeOrders;
    } else if (_filter == 'paid') {
      return _historyOrders;
    }
    return _orders;
  }

  Future<void> _markAsPaid(domain.Order order) async {
    try {
      await _updateStatus(id: order.id, status: AppConstants.statusPaid);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Pedido pagado exitosamente')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _markAsDelivered(domain.Order order) async {
    try {
      await _updateStatus(id: order.id, status: AppConstants.statusDelivered);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Pedido marcado como entregado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    if (status == AppConstants.statusPending) {
      return const Color(0xFFF59E0B);
    } else if (status == AppConstants.statusInProgress) {
      return const Color(0xFF0F62FE);
    } else if (status == AppConstants.statusReady) {
      return const Color(0xFF10B981);
    } else if (status == AppConstants.statusDelivered) {
      return const Color(0xFF06B6D4);
    } else if (status == AppConstants.statusPaid) {
      return const Color(0xFF8B5CF6);
    }
    return Colors.grey;
  }

  String _getStatusLabel(String status) {
    if (status == AppConstants.statusPending) return 'Pendiente';
    if (status == AppConstants.statusInProgress) return 'En Prep.';
    if (status == AppConstants.statusReady) return 'Listo';
    if (status == AppConstants.statusDelivered) return 'Entregado';
    if (status == AppConstants.statusPaid) return 'Pagado';
    return status;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOrders;
    final pendingCount = _orders.where((o) => o.status != AppConstants.statusPaid).length;
    final totalRevenue = _orders
        .where((o) => o.status == AppConstants.statusPaid)
        .fold<double>(0, (sum, o) => sum + o.totalPrice);

    return Scaffold(
      appBar: AppBar(
        title: const Text('💳 Facturación'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: Column(
        children: [
          // Resumen superior
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFFF3F4F6),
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
                          'Ingresos Hoy',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        Text(
                          '\$COP ${(totalRevenue / 1000).toStringAsFixed(0)}K',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Por Cobrar',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                        Text(
                          pendingCount.toString(),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // AI Tip
                if (_loadingAI)
                  const SizedBox(height: 30, child: Center(child: CircularProgressIndicator(strokeWidth: 2)))
                else
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lightbulb, color: Color(0xFF10B981), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _aiPaymentTip,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: const Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Filtros
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Por Cobrar', 'pending_payment'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Historial', 'paid'),
                ],
              ),
            ),
          ),

          // Lista de pedidos
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.receipt_long,
                              size: 48,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            const SizedBox(height: 12),
                            const Text('No hay pedidos en este filtro'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: filtered.length,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          itemBuilder: (ctx, i) {
                            final order = filtered[i];
                            final isPaid = order.status == AppConstants.statusPaid;
                            final isDelivered = order.status == AppConstants.statusDelivered;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Status badge
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: _getStatusColor(order.status).withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.receipt,
                                        color: _getStatusColor(order.status),
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Order info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            order.dishName ?? 'Pedido ${order.id.substring(0, 8)}',
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          if (order.tableName != null)
                                            Text(
                                              order.tableName!,
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: const Color(0xFF6B7280),
                                              ),
                                            ),
                                          if (order.quantity != null && order.quantity! > 1)
                                            Text(
                                              'Cantidad: ${order.quantity}x',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: const Color(0xFF6B7280),
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: _getStatusColor(order.status).withOpacity(0.15),
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  _getStatusLabel(order.status),
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    fontWeight: FontWeight.w600,
                                                    color: _getStatusColor(order.status),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              if (order.createdAt != null)
                                                Text(
                                                  '${order.createdAt!.hour}:${order.createdAt!.minute.toString().padLeft(2, '0')}',
                                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                    color: const Color(0xFF9CA3AF),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Price and Actions
                                    Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          order.totalPrice > 0
                                            ? '\$${(order.totalPrice / 1000).toStringAsFixed(0)}K'
                                            : 'Sin precio',
                                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: order.totalPrice > 0
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFF59E0B),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (!isPaid && !isDelivered)
                                              SizedBox(
                                                width: 36,
                                                height: 36,
                                                child: IconButton(
                                                  icon: const Icon(Icons.check_circle_outline, size: 20),
                                                  color: const Color(0xFF10B981),
                                                  onPressed: () => _markAsDelivered(order),
                                                  tooltip: 'Entregar',
                                                  padding: EdgeInsets.zero,
                                                ),
                                              ),
                                            const SizedBox(width: 4),
                                            if (!isPaid)
                                              SizedBox(
                                                width: 36,
                                                height: 36,
                                                child: IconButton(
                                                  icon: const Icon(Icons.attach_money, size: 20),
                                                  color: const Color(0xFF8B5CF6),
                                                  onPressed: () => _markAsPaid(order),
                                                  tooltip: 'Cobrar',
                                                  padding: EdgeInsets.zero,
                                                ),
                                              )
                                            else
                                              const Icon(Icons.paid, color: Color(0xFF8B5CF6), size: 20),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String value) {
    final isSelected = _filter == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _filter = value),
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
