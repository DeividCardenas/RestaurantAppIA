import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';

class WaiterTablesViewPage extends StatefulWidget {
  const WaiterTablesViewPage({super.key});

  @override
  State<WaiterTablesViewPage> createState() => _WaiterTablesViewPageState();
}

class _WaiterTablesViewPageState extends State<WaiterTablesViewPage> {
  late final GetAllTablesUseCase _getAll;
  late final UpdateTableUseCase _update;
  List<DiningTable> _tables = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _getAll = GetIt.I<GetAllTablesUseCase>();
    _update = GetIt.I<UpdateTableUseCase>();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final list = await _getAll();
      setState(() => _tables = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando mesas: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _buildStatusOption({
    required BuildContext context,
    required String status,
    required IconData icon,
    required Color color,
    required String label,
    required String description,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.1) : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2.5 : 1.5,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.2),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isSelected ? 0.2 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            // Text content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? color : const Color(0xFF1F2937),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Radio indicator
            if (isSelected)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 18,
                ),
              )
            else
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[400]!, width: 2),
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _changeStatus(DiningTable table) async {
    String? selectedStatus = table.status;

    String? newStatus = await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 8,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 400),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header colorido
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: const BoxDecoration(
                      color: Color(0xFF7C3AED),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.table_bar,
                            color: Color(0xFF7C3AED),
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mesa ${table.code}',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Cambiar estado',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Contenido: Opciones de estado
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        // Opción: Libre
                        _buildStatusOption(
                          context: context,
                          status: 'libre',
                          icon: Icons.check_circle_outline,
                          color: const Color(0xFF10B981),
                          label: 'Libre',
                          description: 'Mesa disponible para clientes',
                          isSelected: selectedStatus == 'libre',
                          onTap: () {
                            setState(() => selectedStatus = 'libre');
                          },
                        ),
                        const SizedBox(height: 12),

                        // Opción: Ocupada
                        _buildStatusOption(
                          context: context,
                          status: 'ocupada',
                          icon: Icons.people,
                          color: const Color(0xFF0F62FE),
                          label: 'Ocupada',
                          description: 'Mesa con clientes actualmente',
                          isSelected: selectedStatus == 'ocupada',
                          onTap: () {
                            setState(() => selectedStatus = 'ocupada');
                          },
                        ),
                        const SizedBox(height: 12),

                        // Opción: Reservada
                        _buildStatusOption(
                          context: context,
                          status: 'reservada',
                          icon: Icons.event_note,
                          color: const Color(0xFFF59E0B),
                          label: 'Reservada',
                          description: 'Mesa reservada para un cliente',
                          isSelected: selectedStatus == 'reservada',
                          onTap: () {
                            setState(() => selectedStatus = 'reservada');
                          },
                        ),
                        const SizedBox(height: 24),

                        // Botones
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => Navigator.of(ctx).pop(),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: BorderSide(color: Colors.grey[300]!, width: 2),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: Text(
                                  'Cancelar',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () => Navigator.of(ctx).pop(selectedStatus),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF7C3AED),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 2,
                                  shadowColor: const Color(0xFF7C3AED).withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline, size: 22),
                                    SizedBox(width: 8),
                                    Text(
                                      'Confirmar',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (newStatus == null || newStatus == table.status) return;

    try {
      final updated = await _update(
        id: table.id,
        code: table.code,
        capacity: table.capacity,
        status: newStatus,
      );
      setState(() {
        final idx = _tables.indexWhere((t) => t.id == table.id);
        if (idx >= 0) _tables[idx] = updated;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mesa ${table.code} ahora está: $newStatus')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error actualizando estado: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final occupiedCount = _tables.where((t) => t.status == 'ocupada').length;
    final freeCount = _tables.where((t) => t.status == 'libre').length;
    final reservedCount = _tables.where((t) => t.status == 'reservada').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('🪑 Mesas'),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: Column(
                children: [
                  // Resumen
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildTableStat(
                            label: 'Ocupadas',
                            count: occupiedCount,
                            color: const Color(0xFF0F62FE),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTableStat(
                            label: 'Libres',
                            count: freeCount,
                            color: const Color(0xFF10B981),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildTableStat(
                            label: 'Reservadas',
                            count: reservedCount,
                            color: const Color(0xFFF59E0B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Grid de mesas
                  Expanded(
                    child: GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1,
                      ),
                      padding: const EdgeInsets.all(16),
                      itemCount: _tables.length,
                      itemBuilder: (ctx, i) {
                        final t = _tables[i];
                        return _buildTableTile(t);
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildTableStat({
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

  Widget _buildTableTile(DiningTable t) {
    Color statusColor;
    IconData statusIcon;
    String statusLabel;

    if (t.status == 'ocupada') {
      statusColor = const Color(0xFF0F62FE);
      statusIcon = Icons.people;
      statusLabel = 'Ocupada';
    } else if (t.status == 'reservada') {
      statusColor = const Color(0xFFF59E0B);
      statusIcon = Icons.event_note;
      statusLabel = 'Reservada';
    } else {
      statusColor = const Color(0xFF10B981);
      statusIcon = Icons.check_circle_outline;
      statusLabel = 'Libre';
    }

    return GestureDetector(
      onTap: () => _changeStatus(t),
      child: Container(
        decoration: BoxDecoration(
          color: statusColor.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(statusIcon, color: statusColor, size: 28),
            const SizedBox(height: 8),
            Text(
              'Mesa ${t.code}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Cap: ${t.capacity}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: statusColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                statusLabel,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
