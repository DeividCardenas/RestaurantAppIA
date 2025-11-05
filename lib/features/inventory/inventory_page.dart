import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/injection_container.dart';
import 'package:restaurant_app/domain/entities/stock_movement.dart';
import 'package:restaurant_app/domain/usecases/stock_movement_usecases.dart';
import 'package:restaurant_app/core/constants.dart';

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  GetAllStockMovementsUseCase? _getAll;
  CreateStockMovementUseCase? _create;
  UpdateStockMovementUseCase? _update;
  DeleteStockMovementUseCase? _delete;

  final List<StockMovement> _items = [];
  bool _loading = true;
  String _aiRecommendation = '';
  bool _loadingAI = false;
  late GenerativeModel _model;

  @override
  void initState() {
    super.initState();
    try {
      _getAll = sl<GetAllStockMovementsUseCase>();
      _create = sl<CreateStockMovementUseCase>();
      _update = sl<UpdateStockMovementUseCase>();
      _delete = sl<DeleteStockMovementUseCase>();
      print('✅ Inventory use cases loaded successfully');
    } catch (e) {
      print('❌ Error loading inventory use cases: $e');
    }
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConstants.geminiApiKey,
    );
    _load();
    _loadAIRecommendations();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      print('📦 Loading stock movements...');
      final data = await _getAll?.call() ?? [];
      print('📦 Received ${data.length} stock movements');
      _items
        ..clear()
        ..addAll(data);
    } catch (e) {
      print('❌ Error loading stock movements: $e');
      _items.clear();
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _loadAIRecommendations() async {
    if (!mounted) return;
    setState(() => _loadingAI = true);

    try {
      // Crear un resumen de los movimientos para enviar a IA
      final summary = _items.isEmpty
          ? 'No hay movimientos de inventario registrados.'
          : 'Últimos movimientos de inventario: ${_items.take(10).map((e) => '${e.movementType} de ${e.ingredientName} (${e.quantityMoved})').join(', ')}';

      final response = await _model.generateContent([
        Content.text(
          'Basándote en estos movimientos de inventario: "$summary"'
          '\n\nSugiere 2-3 ingredientes que probablemente necesiten reorden o revisión en un restaurante. '
          'Sé específico y práctico. Responde en español, máximo 3 líneas.',
        )
      ]);

      if (mounted) {
        setState(() {
          _aiRecommendation = response.text?.trim() ?? 'No hay recomendaciones disponibles.';
          _loadingAI = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiRecommendation = 'No se pudo cargar las recomendaciones de IA.';
          _loadingAI = false;
        });
      }
    }
  }

  Future<void> _onCreate() async {
    final res = await _showMovementDialog();
    if (res == null) return;
    if (_create == null) return;
    try {
      final created = await _create!.call(
        ingredientName: res['ingredientName']!,
        movementType: res['movementType']!,
        quantityMoved: double.tryParse(res['quantity'] ?? '') ?? 0.0,
        reason: res['reason']!,
        userId: res['userId'],
      );
      if (!mounted) return;
      setState(() => _items.add(created));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      await _load();
    }
  }

  Future<void> _onEdit(StockMovement sm) async {
    final res = await _showMovementDialog(initial: sm);
    if (res == null) return;
    if (_update == null) return;
    try {
      final updated = await _update!.call(
        id: sm.id,
        ingredientName: res['ingredientName']!,
        movementType: res['movementType']!,
        quantityMoved: double.tryParse(res['quantity'] ?? '') ?? sm.quantityMoved,
        reason: res['reason']!,
        userId: res['userId'],
      );
      if (!mounted) return;
      setState(() {
        final idx = _items.indexWhere((e) => e.id == updated.id);
        if (idx >= 0) _items[idx] = updated;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      await _load();
    }
  }

  Future<void> _onDelete(StockMovement sm) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmar'),
        content: Text('Eliminar movimiento de ${sm.ingredientName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('No')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Sí')),
        ],
      ),
    );
    if (ok != true) return;
    if (_delete == null) return;
    try {
      await _delete!.call(sm.id);
      if (!mounted) return;
      setState(() => _items.removeWhere((e) => e.id == sm.id));
    } catch (_) {
      await _load();
    }
  }

  Future<Map<String, String?>?> _showMovementDialog({StockMovement? initial}) async {
    final ingredientCtrl = TextEditingController(text: initial?.ingredientName ?? '');
    final quantityCtrl = TextEditingController(text: initial?.quantityMoved.toString() ?? '');
    final reasonCtrl = TextEditingController(text: initial?.reason ?? '');
    const typeOptions = ['salida', 'entrada'];
    String movementType = initial?.movementType ?? 'entrada';

    return showDialog<Map<String, String?>>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(initial == null ? 'Agregar Movimiento' : 'Editar movimiento'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: ingredientCtrl,
                  onChanged: (_) => setState(() {}), // Fuerza rebuild cuando cambia el texto
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Producto',
                    hintText: 'Ej: Pollo, Arroz, Tomate',
                  ),
                ),
                const SizedBox(height: 12),
                // Botón de IA para rellenar información
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.lightbulb),
                    label: const Text('Completar con IA'),
                    onPressed: ingredientCtrl.text.isEmpty
                        ? null
                        : () async {
                            setState(() {}); // Mostrar spinner
                            try {
                              final response = await _model.generateContent([
                                Content.text(
                                  'Para un ingrediente de restaurante llamado "${ingredientCtrl.text}", sugiere:\n'
                                  '1. Tipo de movimiento (entrada o salida)\n'
                                  '2. Cantidad típica\n'
                                  '3. Razón/motivo\n\n'
                                  'Responde en JSON así: {"tipo":"entrada","cantidad":"10","razon":"Compra semanal"}\n'
                                  'Responde SOLO el JSON, sin explicaciones.',
                                )
                              ]);

                              final jsonStr = response.text?.trim() ?? '{}';
                              // Limpiar si tiene markdown
                              final cleanJson = jsonStr.replaceAll('```json', '').replaceAll('```', '').trim();
                              
                              try {
                                final parts = cleanJson.split('"tipo":"');
                                if (parts.length > 1) {
                                  movementType = parts[1].split('"')[0];
                                }
                                
                                final qtyMatch = cleanJson.split('"cantidad":"');
                                if (qtyMatch.length > 1) {
                                  quantityCtrl.text = qtyMatch[1].split('"')[0];
                                }
                                
                                final reasonMatch = cleanJson.split('"razon":"');
                                if (reasonMatch.length > 1) {
                                  reasonCtrl.text = reasonMatch[1].split('"')[0];
                                }
                                
                                setState(() {}); // Rebuild para mostrar los cambios
                              } catch (e) {
                                setState(() {});
                              }
                            } catch (e) {
                              if (ctx.mounted) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(content: Text('Error de IA: ${e.toString()}')),
                                );
                              }
                              setState(() {});
                            }
                          },
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: movementType,
                  decoration: const InputDecoration(labelText: 'Tipo de Movimiento'),
                  items: typeOptions.map((t) => DropdownMenuItem(value: t, child: Text(t == 'entrada' ? 'Entrada (Compra)' : 'Salida (Uso)'))).toList(),
                  onChanged: (v) => setState(() => movementType = v ?? movementType),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: quantityCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Cantidad',
                    hintText: '10.5',
                  ),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Razón / Motivo',
                    hintText: 'Ej: Compra semanal, Uso en cocina',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop({
                'ingredientName': ingredientCtrl.text,
                'movementType': movementType,
                'quantity': quantityCtrl.text,
                'reason': reasonCtrl.text,
                'userId': null,
              }),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Inventario'),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _load();
              _loadAIRecommendations();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Card de recomendación de IA
                  if (_aiRecommendation.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange.shade400, Colors.orange.shade600],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.lightbulb, color: Colors.amber, size: 22),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Text(
                                  'Recomendaciones de IA',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              if (_loadingAI)
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _aiRecommendation,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  // Lista de movimientos
                  if (_items.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No hay movimientos'),
                    )
                  else
                    RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(8),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, i) {
                          final sm = _items[i];
                          return ListTile(
                            title: Text('${sm.movementType.toUpperCase()} - ${sm.ingredientName}'),
                            subtitle: Text('Cantidad: ${sm.quantityMoved} - Razón: ${sm.reason}'),
                            onTap: () => _onEdit(sm),
                            trailing: IconButton(icon: const Icon(Icons.delete), onPressed: () => _onDelete(sm)),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onCreate,
        child: const Icon(Icons.add),
      ),
    );
  }
}
