import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/domain/entities/dining_table.dart';
import 'package:restaurant_app/domain/entities/reservation.dart';
import 'package:restaurant_app/domain/usecases/table_usecases.dart';
import 'package:restaurant_app/domain/usecases/reservation_usecases.dart';

class WaiterReservationsPage extends StatefulWidget {
  const WaiterReservationsPage({super.key});

  @override
  State<WaiterReservationsPage> createState() => _WaiterReservationsPageState();
}

class _WaiterReservationsPageState extends State<WaiterReservationsPage> {
  late final GetAllTablesUseCase _getTables;
  late final GetReservationsByTableUseCase _getByTable;
  late final CreateReservationUseCase _create;
  late final DeleteReservationUseCase _delete;

  List<DiningTable> _tables = [];
  final List<Reservation> _allReservations = [];
  DiningTable? _selectedTable; // null means "All"
  bool _loading = false;
  bool _showAll = true;

  @override
  void initState() {
    super.initState();
    _getTables = GetIt.I<GetAllTablesUseCase>();
    _getByTable = GetIt.I<GetReservationsByTableUseCase>();
    _create = GetIt.I<CreateReservationUseCase>();
    _delete = GetIt.I<DeleteReservationUseCase>();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final tables = await _getTables();
      _tables = tables;

      // Load ALL reservations from all tables
      _allReservations.clear();
      for (final table in _tables) {
        try {
          final reservations = await _getByTable(table.id);
          // Add table info to each reservation for display
          _allReservations.addAll(reservations);
        } catch (e) {
          // Continue loading other tables even if one fails
          print('Error loading reservations for table ${table.code}: $e');
        }
      }

      // Sort by date (most recent first)
      _allReservations.sort((a, b) => b.reservedAt.compareTo(a.reservedAt));

      setState(() {});
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleView(bool showAll) {
    setState(() {
      _showAll = showAll;
      if (!showAll && _selectedTable == null && _tables.isNotEmpty) {
        _selectedTable = _tables.first;
      }
    });
  }

  Future<void> _pickTable(DiningTable? t) async {
    setState(() => _selectedTable = t);
  }

  List<Reservation> get _displayedReservations {
    if (_showAll) {
      return _allReservations;
    } else if (_selectedTable != null) {
      return _allReservations.where((r) => r.tableId == _selectedTable!.id).toList();
    }
    return [];
  }

  String? _getTableCode(String tableId) {
    try {
      return _tables.firstWhere((t) => t.id == tableId).code;
    } catch (e) {
      return null;
    }
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Color color,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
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
        children: [
          Container(
            padding: const EdgeInsets.all(16),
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
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: TextField(
                controller: controller,
                keyboardType: keyboardType,
                onChanged: onChanged,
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

  Future<void> _createReservation() async {
    if (_tables.isEmpty) return;
    final customerCtrl = TextEditingController();
    final personasCtrl = TextEditingController(text: '2');
    DateTime when = DateTime.now().add(const Duration(hours: 1));
    int party = 2;
    DiningTable? table = _selectedTable ?? _tables.first;

    final res = await showDialog<Map<String, dynamic>>(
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
                      decoration: const BoxDecoration(
                        color: Color(0xFFF59E0B),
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
                              Icons.event_available,
                              color: Color(0xFFF59E0B),
                              size: 32,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Nueva Reservación',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Agenda una reserva para un cliente',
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

                    // Contenido del formulario
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          // Selector de Mesa
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: Colors.grey[200]!, width: 1.5),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF0F62FE).withValues(alpha: 0.08),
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
                                    color: const Color(0xFF0F62FE).withValues(alpha: 0.1),
                                    borderRadius: const BorderRadius.only(
                                      topLeft: Radius.circular(12),
                                      bottomLeft: Radius.circular(12),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.table_bar,
                                    color: Color(0xFF0F62FE),
                                    size: 22,
                                  ),
                                ),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: DropdownButtonFormField<DiningTable>(
                                      initialValue: table,
                                      decoration: const InputDecoration(
                                        hintText: 'Selecciona una mesa',
                                        border: InputBorder.none,
                                        isDense: true,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.black87,
                                      ),
                                      items: _tables
                                          .map((t) => DropdownMenuItem(
                                                value: t,
                                                child: Text('Mesa ${t.code} (Cap: ${t.capacity})'),
                                              ))
                                          .toList(),
                                      onChanged: (v) {
                                        setState(() {
                                          table = v;
                                        });
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Campo Nombre del Cliente
                          _buildInputField(
                            controller: customerCtrl,
                            icon: Icons.person,
                            hint: 'Nombre del Cliente',
                            color: const Color(0xFFFF6B35),
                          ),
                          const SizedBox(height: 16),

                          // Campo Número de Personas
                          _buildInputField(
                            controller: personasCtrl,
                            icon: Icons.group,
                            hint: 'Número de Personas',
                            color: const Color(0xFF7C3AED),
                            keyboardType: TextInputType.number,
                            onChanged: (v) => party = int.tryParse(v) ?? party,
                          ),
                          const SizedBox(height: 16),

                          // Campo Fecha y Hora
                          GestureDetector(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: ctx,
                                initialDate: when,
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 30)),
                              );
                              if (date != null) {
                                if (ctx.mounted) {
                                  final time = await showTimePicker(
                                    context: ctx,
                                    initialTime: TimeOfDay.fromDateTime(when),
                                  );
                                  if (time != null) {
                                    setState(() {
                                      when = DateTime(date.year, date.month, date.day, time.hour, time.minute);
                                    });
                                  }
                                }
                              }
                            },
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: Colors.grey[200]!, width: 1.5),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF059669).withValues(alpha: 0.08),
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
                                      color: const Color(0xFF059669).withValues(alpha: 0.1),
                                      borderRadius: const BorderRadius.only(
                                        topLeft: Radius.circular(12),
                                        bottomLeft: Radius.circular(12),
                                      ),
                                    ),
                                    child: const Icon(
                                      Icons.calendar_today,
                                      color: Color(0xFF059669),
                                      size: 22,
                                    ),
                                  ),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                      child: Text(
                                        when.toString().substring(0, 16),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(right: 12),
                                    child: Icon(
                                      Icons.arrow_drop_down,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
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
                                    if (customerCtrl.text.trim().isEmpty) {
                                      return;
                                    }
                                    Navigator.of(ctx).pop({
                                      'table': table,
                                      'name': customerCtrl.text.trim(),
                                      'party': party,
                                      'at': when,
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF59E0B),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    elevation: 2,
                                    shadowColor: const Color(0xFFF59E0B).withValues(alpha: 0.4),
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
                                        'Crear Reservación',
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
          ),
        );
      },
    );

    if (res == null) return;
    final t = res['table'] as DiningTable;
    final name = (res['name'] as String).trim();
    final partySize = res['party'] as int;
    final at = res['at'] as DateTime;

    try {
      final created = await _create(tableId: t.id, customerName: name, reservedAt: at, partySize: partySize, status: 'confirmada');
      setState(() {
        _allReservations.insert(0, created);
        _allReservations.sort((a, b) => b.reservedAt.compareTo(a.reservedAt));
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error creando: $e')));
      }
    }
  }

  Future<void> _deleteReservation(Reservation r) async {
    try {
      await _delete(r.id);
      setState(() => _allReservations.removeWhere((x) => x.id == r.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error eliminando: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📅 Reservaciones'),
        elevation: 0,
        actions: [
          IconButton(onPressed: _load, icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _createReservation, icon: const Icon(Icons.add)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Toggle entre Ver Todas y Filtrar por Mesa
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildToggleButton(
                          label: 'Todas',
                          icon: Icons.list,
                          isSelected: _showAll,
                          onTap: () => _toggleView(true),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildToggleButton(
                          label: 'Por Mesa',
                          icon: Icons.table_bar,
                          isSelected: !_showAll,
                          onTap: () => _toggleView(false),
                        ),
                      ),
                    ],
                  ),
                ),
                // Selector de mesa (solo visible cuando no se muestran todas)
                if (!_showAll)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFF6B7280).withValues(alpha: 0.3),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButton<DiningTable>(
                        value: _selectedTable,
                        hint: const Text('Selecciona mesa'),
                        underline: const SizedBox(),
                        isExpanded: true,
                        items: _tables
                            .map((t) => DropdownMenuItem(
                                  value: t,
                                  child: Text('Mesa ${t.code} (Cap: ${t.capacity})'),
                                ))
                            .toList(),
                        onChanged: _pickTable,
                      ),
                    ),
                  ),
                if (!_showAll) const SizedBox(height: 16),
                // Lista de reservaciones
                Expanded(
                  child: _displayedReservations.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event_note,
                                size: 48,
                                color: Colors.grey.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 12),
                              Text(_showAll
                                  ? 'No hay reservaciones'
                                  : 'No hay reservaciones para esta mesa'),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _load,
                          child: ListView.builder(
                            itemCount: _displayedReservations.length,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemBuilder: (ctx, i) {
                              final r = _displayedReservations[i];
                              return _buildReservationCard(r);
                            },
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildToggleButton({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFF59E0B) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFF59E0B)
                : const Color(0xFF6B7280).withValues(alpha: 0.3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF6B7280),
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF6B7280),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReservationCard(Reservation r) {
    final dateStr = r.reservedAt.toLocal().toString().substring(0, 16);
    final timeStr = r.reservedAt.toLocal().toString().substring(11, 16);
    final tableCode = _getTableCode(r.tableId);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.person,
                color: Color(0xFFF59E0B),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.customerName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      // Show table code when viewing all reservations
                      if (_showAll && tableCode != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F62FE).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.table_bar,
                                size: 12,
                                color: Color(0xFF0F62FE),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                tableCode,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF0F62FE),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$dateStr a las $timeStr · ${r.partySize} personas',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      r.status.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF59E0B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Delete button
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: () => _deleteReservation(r),
            ),
          ],
        ),
      ),
    );
  }
}
