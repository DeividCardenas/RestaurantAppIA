import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;
import 'package:restaurant_app/domain/usecases/order_usecases.dart';
import 'package:restaurant_app/domain/usecases/menu_usecases.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';
import 'package:restaurant_app/domain/entities/dish.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/features/auth/auth_bloc.dart';

class WaiterOrdersPage extends StatefulWidget {
  const WaiterOrdersPage({super.key});

  @override
  State<WaiterOrdersPage> createState() => _WaiterOrdersPageState();
}

class _WaiterOrdersPageState extends State<WaiterOrdersPage> {
  late final GetMyOrdersUseCase _getMyOrders;
  late final CreateOrderItemUseCase _createItem;
  late final DeleteOrderItemUseCase _deleteItem;
  late final UpdateOrderStatusUseCase _updateStatus;
  late final GetAllDishesUseCase _getDishes;
  late final GetAllTablesUseCase _getTables;

  List<domain.Order> _orders = [];
  List<Dish> _dishes = [];
  List<DiningTable> _tables = [];
  bool _loading = false;

  String get _userId => (context.read<AuthBloc>().state as Authenticated).user.id;

  @override
  void initState() {
    super.initState();
    _getMyOrders = GetIt.I<GetMyOrdersUseCase>();
    _createItem = GetIt.I<CreateOrderItemUseCase>();
    _deleteItem = GetIt.I<DeleteOrderItemUseCase>();
    _updateStatus = GetIt.I<UpdateOrderStatusUseCase>();
    _getDishes = GetIt.I<GetAllDishesUseCase>();
    _getTables = GetIt.I<GetAllTablesUseCase>();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final res = await Future.wait([
        _getMyOrders(createdBy: _userId),
        _getDishes(),
        _getTables(),
      ]);
      setState(() {
        _orders = (res[0] as List<domain.Order>);
        _dishes = (res[1] as List<Dish>);
        _tables = (res[2] as List<DiningTable>);
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _create() async {
    final selectedItems = <Dish, int>{}; // Dish -> Quantity
    DiningTable? selectedTable;

    final res = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('📋 Nuevo Pedido'),
          contentPadding: const EdgeInsets.all(20),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Selector de mesa
                const Text(
                  'Mesa (opcional)',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<DiningTable>(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.table_bar),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  hint: const Text('Selecciona mesa'),
                  items: _tables.map((t) => DropdownMenuItem(value: t, child: Text('Mesa ${t.code}'))).toList(),
                  onChanged: (v) => selectedTable = v,
                ),
                const SizedBox(height: 20),
                
                // Selector de platos
                const Text(
                  'Platos',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  constraints: const BoxConstraints(maxHeight: 250),
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ..._dishes.asMap().entries.map((entry) {
                          final i = entry.key;
                          final dish = entry.value;
                          final quantity = selectedItems[dish] ?? 0;
                          
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dish.name,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w600,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '\$COP ${(dish.price * 4800).toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF0F62FE),
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Selector de cantidad
                                    if (quantity > 0)
                                      Row(
                                        children: [
                                          IconButton(
                                            icon: const Icon(Icons.remove_circle_outline, size: 20),
                                            onPressed: () {
                                              setState(() {
                                                if (quantity > 1) {
                                                  selectedItems[dish] = quantity - 1;
                                                } else {
                                                  selectedItems.remove(dish);
                                                }
                                              });
                                            },
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                          SizedBox(
                                            width: 30,
                                            child: Text(
                                              quantity.toString(),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.add_circle_outline, size: 20),
                                            onPressed: () {
                                              setState(() => selectedItems[dish] = quantity + 1);
                                            },
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                          ),
                                        ],
                                      )
                                    else
                                      ElevatedButton(
                                        onPressed: () {
                                          setState(() => selectedItems[dish] = 1);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                          backgroundColor: const Color(0xFF0F62FE),
                                          minimumSize: const Size(80, 36),
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: const Text(
                                          'Agregar',
                                          style: TextStyle(fontSize: 12, color: Colors.white),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (i < _dishes.length - 1)
                                const Divider(height: 1, indent: 12, endIndent: 12),
                            ],
                          );
                        }),
                      ],
                    ),
                  ),
                ),
                
                // Resumen de seleccionados
                if (selectedItems.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F62FE).withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Resumen',
                          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        ...selectedItems.entries.map((e) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '${e.value}x ${e.key.name}',
                                  style: const TextStyle(fontSize: 12),
                                ),
                                Text(
                                  '\$COP ${(e.key.price * e.value * 4800).toStringAsFixed(0)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF0F62FE),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),
                        const Divider(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                            Text(
                              '\$COP ${selectedItems.entries.fold<double>(0, (sum, e) => sum + (e.key.price * e.value * 4800)).toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Color(0xFF0F62FE),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: selectedItems.isEmpty
                  ? null
                  : () => Navigator.of(ctx).pop({
                        'items': selectedItems,
                        'table': selectedTable,
                      }),
              child: const Text('Crear Pedido'),
            ),
          ],
        ),
      ),
    );

    if (res == null || (res['items'] as Map<Dish, int>).isEmpty) return;

    final items = res['items'] as Map<Dish, int>;
    final table = res['table'] as DiningTable?;

    try {
      // Crear un pedido por cada plato seleccionado
      for (final entry in items.entries) {
        final dish = entry.key;
        final quantity = entry.value;
        
        final created = await _createItem(
          tableId: table?.id,
          dishId: dish.id,
          quantity: quantity,
          createdBy: _userId,
          status: AppConstants.statusPending,
        );
        setState(() => _orders.insert(0, created));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('✅ ${items.length} platos agregados')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error creando pedidos: $e')));
      }
    }
  }

  Future<void> _delete(domain.Order o) async {
    if (o.status != AppConstants.statusPending) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Solo puedes eliminar pedidos pendientes')));
      return;
    }
    try {
      await _deleteItem(id: o.id);
      setState(() => _orders.removeWhere((x) => x.id == o.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error eliminando: $e')));
      }
    }
  }

  Future<void> _markAsDelivered(domain.Order o) async {
    if (o.status != AppConstants.statusReady) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Solo puedes entregar pedidos listos')));
      return;
    }
    try {
      final updated = await _updateStatus(id: o.id, status: AppConstants.statusDelivered);
      setState(() {
        final idx = _orders.indexWhere((x) => x.id == o.id);
        if (idx >= 0) _orders[idx] = updated;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Pedido entregado')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error marcando como entregado: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final statusCounts = {
      'pending': _orders.where((o) => o.status == AppConstants.statusPending).length,
      'ready': _orders.where((o) => o.status == AppConstants.statusReady).length,
      'delivered': _orders.where((o) => o.status == 'delivered').length,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('📋 Mis Pedidos'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _create,
        tooltip: 'Nuevo Pedido',
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: Column(
                children: [
                  // Resumen rápido
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildQuickStat(
                            label: 'Pendientes',
                            count: statusCounts['pending'] ?? 0,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickStat(
                            label: 'Listos',
                            count: statusCounts['ready'] ?? 0,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickStat(
                            label: 'Entregados',
                            count: statusCounts['delivered'] ?? 0,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Lista de pedidos
                  Expanded(
                    child: _orders.isEmpty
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
                                const Text('No hay pedidos'),
                              ],
                            ),
                          )
                        : ListView.builder(
                            itemCount: _orders.length,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (ctx, i) {
                              final o = _orders[i];
                              return _buildOrderCard(o);
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildQuickStat({
    required String label,
    required int count,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Text(
            count.toString(),
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: const Color(0xFF6B7280),
                ),
          ),
        ],
      ),
    );
  }

  String _getDishName(String? dishId) {
    if (dishId == null) return 'Plato desconocido';
    try {
      final dish = _dishes.firstWhere((d) => d.id == dishId);
      return dish.name;
    } catch (e) {
      return 'Plato no encontrado';
    }
  }

  String? _getTableCode(String? tableId) {
    if (tableId == null) return null;
    try {
      final table = _tables.firstWhere((t) => t.id == tableId);
      return table.code;
    } catch (e) {
      return null;
    }
  }

  Widget _buildOrderCard(domain.Order o) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    if (o.status == AppConstants.statusPending) {
      statusColor = const Color(0xFFF59E0B);
      statusIcon = Icons.schedule;
      statusText = 'PENDIENTE';
    } else if (o.status == AppConstants.statusReady) {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle;
      statusText = 'LISTO';
    } else {
      statusColor = const Color(0xFF6B7280);
      statusIcon = Icons.done_all;
      statusText = 'ENTREGADO';
    }

    final dishName = _getDishName(o.dishId);
    final tableCode = _getTableCode(o.tableId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: statusColor.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Dish name and status
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F62FE).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      color: Color(0xFF0F62FE),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          dishName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.people,
                              size: 14,
                              color: Colors.grey[600],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${o.quantity ?? 1} ${(o.quantity ?? 1) == 1 ? 'porción' : 'porciones'}',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Status badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(8),
                      boxShadow: [
                        BoxShadow(
                          color: statusColor.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          statusIcon,
                          color: Colors.white,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          statusText,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Divider
              const SizedBox(height: 12),
              Divider(color: Colors.grey[200], height: 1),
              const SizedBox(height: 12),

              // Details and actions
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Left side: Info badges
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        // Table info
                        if (tableCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.table_bar,
                                  color: Color(0xFF7C3AED),
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Mesa $tableCode',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF7C3AED),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Created at
                        if (o.createdAt != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.access_time,
                                  color: Colors.grey[600],
                                  size: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  o.createdAt!.toString().substring(11, 16),
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Right side: Actions
                  if (o.status == AppConstants.statusPending)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.delete_outline, size: 22),
                        color: Colors.red[600],
                        onPressed: () => _delete(o),
                        tooltip: 'Eliminar pedido',
                        padding: const EdgeInsets.all(8),
                      ),
                    )
                  else if (o.status == AppConstants.statusReady)
                    ElevatedButton.icon(
                      onPressed: () => _markAsDelivered(o),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Entregar', style: TextStyle(fontSize: 13)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        elevation: 2,
                        shadowColor: const Color(0xFF10B981).withValues(alpha: 0.4),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        minimumSize: const Size(0, 36),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
