import 'package:flutter/material.dart';
import 'package:restaurant_app/injection_container.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';
import 'package:restaurant_app/domain/usecases/reservation_usecases.dart';
import 'package:restaurant_app/domain/entities/reservation.dart';

class TablesPage extends StatefulWidget {
  const TablesPage({super.key});

  @override
  State<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends State<TablesPage> {
  GetAllTablesUseCase? _getAll;
  CreateTableUseCase? _create;
  UpdateTableUseCase? _update;
  DeleteTableUseCase? _delete;
  GetReservationsByTableUseCase? _getReservations;
  CreateReservationUseCase? _createReservation;
  UpdateReservationUseCase? _updateReservation;
  DeleteReservationUseCase? _deleteReservation;

  final List<DiningTable> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    try {
      _getAll = sl<GetAllTablesUseCase>();
      _create = sl<CreateTableUseCase>();
      _update = sl<UpdateTableUseCase>();
      _delete = sl<DeleteTableUseCase>();
      _getReservations = sl<GetReservationsByTableUseCase>();
      _createReservation = sl<CreateReservationUseCase>();
      _updateReservation = sl<UpdateReservationUseCase>();
      _deleteReservation = sl<DeleteReservationUseCase>();
    } catch (_) {}
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _getAll?.call() ?? [];
      _items
        ..clear()
        ..addAll(data);
    } catch (_) {
      _items.clear();
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Color color,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    bool enabled = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: maxLines > 1 ? CrossAxisAlignment.start : CrossAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(maxLines > 1 ? 12 : 16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                bottomLeft: Radius.circular(12),
              ),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 16,
                vertical: maxLines > 1 ? 8 : 4,
              ),
              child: TextField(
                controller: controller,
                maxLines: maxLines,
                keyboardType: keyboardType,
                enabled: enabled,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: hint,
                  hintStyle: TextStyle(
                    color: Colors.grey[400],
                    fontWeight: FontWeight.normal,
                  ),
                  border: InputBorder.none,
                  isDense: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openReservations(DiningTable t) async {
    if (_getReservations == null || _createReservation == null || _updateReservation == null || _deleteReservation == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Servicios de reserva no disponibles')));
      return;
    }
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => _TableReservationsPage(
        table: t,
        getReservations: _getReservations!,
        createReservation: _createReservation!,
        updateReservation: _updateReservation!,
        deleteReservation: _deleteReservation!,
      ),
    ));
    // refresh status if needed later based on reservations
  }

  Future<void> _onCreate() async {
    final res = await _showTableDialog();
    if (res == null) return;
    if (_create == null) return;
    try {
      final created = await _create!.call(
        code: res['code']!,
        capacity: int.tryParse(res['capacity'] ?? '') ?? 0,
        status: res['status']!,
      );
      if (!mounted) return;
      setState(() => _items.add(created));
    } catch (_) {
      await _load();
    }
  }

  Future<void> _onEdit(DiningTable t) async {
    final res = await _showTableDialog(initial: t);
    if (res == null) return;
    if (_update == null) return;
    try {
      final updated = await _update!.call(
        id: t.id,
        code: res['code']!,
        capacity: int.tryParse(res['capacity'] ?? '') ?? 0,
        status: res['status']!,
      );
      if (!mounted) return;
      setState(() {
        final idx = _items.indexWhere((e) => e.id == updated.id);
        if (idx >= 0) _items[idx] = updated;
      });
    } catch (_) {
      await _load();
    }
  }

  Future<void> _onDelete(DiningTable t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar'),
        content: Text('Eliminar mesa ${t.code}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sí')),
        ],
      ),
    );
    if (ok != true) return;
    if (_delete == null) return;
    try {
      await _delete!.call(t.id);
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == t.id));
    } catch (_) {
      await _load();
    }
  }

  Future<Map<String, String>?> _showTableDialog({DiningTable? initial}) async {
    final codeCtrl = TextEditingController(text: initial?.code ?? '');
    final capacityCtrl = TextEditingController(text: initial?.capacity.toString() ?? '');
    const statusOptions = ['libre', 'ocupada', 'reservada'];
    String status = initial?.status ?? 'libre';

    return showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) => Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
            elevation: 8,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 450),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Header colorido
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: initial == null ? const Color(0xFF0F62FE) : const Color(0xFF7C3AED),
                        borderRadius: const BorderRadius.only(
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
                            child: Icon(
                              initial == null ? Icons.table_restaurant : Icons.edit_note,
                              color: initial == null ? const Color(0xFF0F62FE) : const Color(0xFF7C3AED),
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  initial == null ? 'Crear Mesa' : 'Editar Mesa',
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  initial == null
                                    ? 'Agrega una nueva mesa al restaurante'
                                    : 'Modifica la información de la mesa',
                                  style: const TextStyle(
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

                    // Contenido del formulario
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Campo Código
                          _buildInputField(
                            controller: codeCtrl,
                            icon: Icons.tag,
                            hint: 'Código / Número de mesa',
                            color: const Color(0xFFFF6B35),
                          ),
                          const SizedBox(height: 16),

                          // Campo Capacidad
                          _buildInputField(
                            controller: capacityCtrl,
                            icon: Icons.person_outline,
                            hint: 'Capacidad de personas',
                            color: const Color(0xFF059669),
                            keyboardType: TextInputType.number,
                          ),
                          const SizedBox(height: 16),

                          // Campo Estado (Dropdown)
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey[200]!, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF7C3AED).withValues(alpha: 0.1),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.info_outline,
                                    color: Color(0xFF7C3AED),
                                    size: 22,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DropdownButtonFormField<String>(
                                      initialValue: status,
                                      decoration: const InputDecoration(
                                        hintText: 'Estado de la mesa',
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                      items: statusOptions.map((s) {
                                        IconData icon;
                                        Color iconColor;
                                        switch (s) {
                                          case 'libre':
                                            icon = Icons.check_circle;
                                            iconColor = const Color(0xFF16A34A);
                                            break;
                                          case 'ocupada':
                                            icon = Icons.people;
                                            iconColor = const Color(0xFFDC2626);
                                            break;
                                          case 'reservada':
                                            icon = Icons.event;
                                            iconColor = const Color(0xFFF59E0B);
                                            break;
                                          default:
                                            icon = Icons.help_outline;
                                            iconColor = Colors.grey;
                                        }
                                        return DropdownMenuItem(
                                          value: s,
                                          child: Row(
                                            children: [
                                              Icon(icon, size: 18, color: iconColor),
                                              const SizedBox(width: 8),
                                              Text(s.toUpperCase()),
                                            ],
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (v) {
                                        setState(() {
                                          status = v ?? status;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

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
                                  onPressed: () {
                                    if (codeCtrl.text.isEmpty || capacityCtrl.text.isEmpty) {
                                      return;
                                    }
                                    Navigator.of(ctx).pop({
                                      'code': codeCtrl.text,
                                      'capacity': capacityCtrl.text,
                                      'status': status,
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: initial == null ? const Color(0xFF0F62FE) : const Color(0xFF7C3AED),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    elevation: 2,
                                    shadowColor: (initial == null ? const Color(0xFF0F62FE) : const Color(0xFF7C3AED)).withValues(alpha: 0.4),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        initial == null ? Icons.add_circle_outline : Icons.check_circle_outline,
                                        size: 22,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        initial == null ? 'Crear Mesa' : 'Guardar Cambios',
                                        style: const TextStyle(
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
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final libre = _items.where((t) => t.status == 'libre').length;
    final ocupada = _items.where((t) => t.status == 'ocupada').length;
    final reservada = _items.where((t) => t.status == 'reservada').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Mesas'),
        backgroundColor: const Color(0xFF0F62FE),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_items.isEmpty
              ? const Center(child: Text('No hay mesas'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Statistics Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                Icons.table_restaurant,
                                _items.length.toString(),
                                'Total',
                                const Color(0xFF0F62FE),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.check_circle_outline,
                                libre.toString(),
                                'Libres',
                                const Color(0xFF16A34A),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.people,
                                ocupada.toString(),
                                'Ocupadas',
                                const Color(0xFFDC2626),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.event,
                                reservada.toString(),
                                'Reservadas',
                                const Color(0xFFF59E0B),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Tables List
                      ..._items.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildTableCard(t),
                      )),
                    ],
                  ),
                )),
      floatingActionButton: FloatingActionButton(
        onPressed: _onCreate,
        backgroundColor: const Color(0xFF0F62FE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildTableCard(DiningTable t) {
    Color statusColor;
    IconData statusIcon;
    switch (t.status) {
      case 'libre':
        statusColor = const Color(0xFF16A34A);
        statusIcon = Icons.check_circle;
        break;
      case 'ocupada':
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.people;
        break;
      case 'reservada':
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.event;
        break;
      default:
        statusColor = const Color(0xFF6B7280);
        statusIcon = Icons.help_outline;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: () => _onEdit(t),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F62FE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.table_restaurant,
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
                          'Mesa ${t.code}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 14, color: Color(0xFF6B7280)),
                            const SizedBox(width: 4),
                            Text(
                              'Capacidad: ${t.capacity}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          t.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: () => _openReservations(t),
                    icon: const Icon(Icons.event, size: 18),
                    label: const Text('Reservas'),
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFF0F62FE),
                      backgroundColor: const Color(0xFF0F62FE).withOpacity(0.1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined),
                        color: const Color(0xFF0F62FE),
                        onPressed: () => _onEdit(t),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        color: const Color(0xFFDC2626),
                        onPressed: () => _onDelete(t),
                      ),
                    ],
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

class _TableReservationsPage extends StatefulWidget {
  final DiningTable table;
  final GetReservationsByTableUseCase getReservations;
  final CreateReservationUseCase createReservation;
  final UpdateReservationUseCase updateReservation;
  final DeleteReservationUseCase deleteReservation;

  const _TableReservationsPage({
    required this.table,
    required this.getReservations,
    required this.createReservation,
    required this.updateReservation,
    required this.deleteReservation,
  });

  @override
  State<_TableReservationsPage> createState() => _TableReservationsPageState();
}

class _TableReservationsPageState extends State<_TableReservationsPage> {
  final List<Reservation> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await widget.getReservations.call(widget.table.id);
      _items
        ..clear()
        ..addAll(data);
    } catch (_) {
      _items.clear();
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _onCreate() async {
    final res = await _showReservationDialog();
    if (res == null) return;
    try {
      final created = await widget.createReservation.call(
        tableId: widget.table.id,
        customerName: res['customerName']!,
        reservedAt: DateTime.parse(res['reservedAt']!),
        partySize: int.tryParse(res['partySize'] ?? '') ?? 1,
        status: res['status']!,
      );
      if (!mounted) return;
      setState(() => _items.add(created));
    } catch (_) {
      await _load();
    }
  }

  Future<void> _onEdit(Reservation r) async {
    final res = await _showReservationDialog(initial: r);
    if (res == null) return;
    try {
      final updated = await widget.updateReservation.call(
        id: r.id,
        tableId: widget.table.id,
        customerName: res['customerName']!,
        reservedAt: DateTime.parse(res['reservedAt']!),
        partySize: int.tryParse(res['partySize'] ?? '') ?? r.partySize,
        status: res['status']!,
      );
      if (!mounted) return;
      setState(() {
        final idx = _items.indexWhere((e) => e.id == updated.id);
        if (idx >= 0) _items[idx] = updated;
      });
    } catch (_) {
      await _load();
    }
  }

  Future<void> _onDelete(Reservation r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar'),
        content: Text('Eliminar reserva de ${r.customerName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sí')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await widget.deleteReservation.call(r.id);
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == r.id));
    } catch (_) {
      await _load();
    }
  }

  Future<Map<String, String>?> _showReservationDialog({Reservation? initial}) async {
    final nameCtrl = TextEditingController(text: initial?.customerName ?? '');
    final dateCtrl = TextEditingController(text: (initial?.reservedAt.toIso8601String() ?? ''));
    final sizeCtrl = TextEditingController(text: initial?.partySize.toString() ?? '1');
    const statusOptions = ['reserved', 'cancelled', 'completed'];
    String status = initial?.status ?? 'reserved';
    return showDialog<Map<String, String>>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(initial == null ? 'Crear reserva' : 'Editar reserva'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Cliente')),
              TextField(controller: dateCtrl, decoration: const InputDecoration(labelText: 'Fecha hora (ISO 8601)')),
              TextField(controller: sizeCtrl, decoration: const InputDecoration(labelText: 'Personas'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(labelText: 'Estado'),
                items: statusOptions.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => status = v ?? status,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop({
              'customerName': nameCtrl.text,
              'reservedAt': dateCtrl.text,
              'partySize': sizeCtrl.text,
              'status': status,
            }),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reserved = _items.where((r) => r.status == 'reserved').length;
    final completed = _items.where((r) => r.status == 'completed').length;
    final cancelled = _items.where((r) => r.status == 'cancelled').length;

    return Scaffold(
      appBar: AppBar(
        title: Text('Reservas - Mesa ${widget.table.code}'),
        backgroundColor: const Color(0xFF0F62FE),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : (_items.isEmpty
              ? const Center(child: Text('No hay reservas'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      // Statistics Card
                      Card(
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem(
                                Icons.event,
                                _items.length.toString(),
                                'Total',
                                const Color(0xFF0F62FE),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.pending,
                                reserved.toString(),
                                'Pendientes',
                                const Color(0xFFF59E0B),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.check_circle,
                                completed.toString(),
                                'Completadas',
                                const Color(0xFF16A34A),
                              ),
                              const SizedBox(
                                height: 40,
                                child: VerticalDivider(thickness: 1),
                              ),
                              _buildStatItem(
                                Icons.cancel,
                                cancelled.toString(),
                                'Canceladas',
                                const Color(0xFFDC2626),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Reservations List
                      ..._items.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _buildReservationCard(r),
                      )),
                    ],
                  ),
                )),
      floatingActionButton: FloatingActionButton(
        onPressed: _onCreate,
        backgroundColor: const Color(0xFF0F62FE),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF6B7280),
          ),
        ),
      ],
    );
  }

  Widget _buildReservationCard(Reservation r) {
    Color statusColor;
    IconData statusIcon;
    switch (r.status) {
      case 'reserved':
        statusColor = const Color(0xFFF59E0B);
        statusIcon = Icons.pending;
        break;
      case 'completed':
        statusColor = const Color(0xFF16A34A);
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = const Color(0xFFDC2626);
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = const Color(0xFF6B7280);
        statusIcon = Icons.help_outline;
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      child: InkWell(
        onTap: () => _onEdit(r),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F62FE).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person,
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
                          r.customerName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.group_outlined, size: 14, color: Color(0xFF6B7280)),
                            const SizedBox(width: 4),
                            Text(
                              '${r.partySize} personas',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: statusColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(statusIcon, size: 14, color: statusColor),
                        const SizedBox(width: 4),
                        Text(
                          r.status.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: statusColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.access_time, size: 16, color: Color(0xFF6B7280)),
                    const SizedBox(width: 8),
                    Text(
                      '${r.reservedAt.day}/${r.reservedAt.month}/${r.reservedAt.year} - ${r.reservedAt.hour.toString().padLeft(2, '0')}:${r.reservedAt.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: Color(0xFF374151),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined),
                    color: const Color(0xFF0F62FE),
                    onPressed: () => _onEdit(r),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    color: const Color(0xFFDC2626),
                    onPressed: () => _onDelete(r),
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

