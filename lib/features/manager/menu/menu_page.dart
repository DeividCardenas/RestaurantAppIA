import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/injection_container.dart';
import 'package:restaurant_app/domain/usecases/menu_usecases.dart';
import 'package:restaurant_app/domain/entities/dish.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:intl/intl.dart';

/// Simple manager page for dishes (Menu).
/// - Displays prices in COP (converted from stored USD using AppConstants.usdToCop)
/// - Accepts price input in COP and converts to USD before persisting
/// - Updates the local list immediately after create/update/delete
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  GetAllDishesUseCase? _getAll;
  CreateDishUseCase? _create;
  UpdateDishUseCase? _update;
  DeleteDishUseCase? _delete;

  final List<Dish> _cachedDishes = [];
  bool _loading = true;
  String _aiSuggestion = '';
  bool _loadingAI = false;
  late GenerativeModel _model;

  @override
  void initState() {
    super.initState();
    try {
      _getAll = sl<GetAllDishesUseCase>();
      _create = sl<CreateDishUseCase>();
      _update = sl<UpdateDishUseCase>();
      _delete = sl<DeleteDishUseCase>();
    } catch (e) {
      // ignore: avoid_print
      print('DI lookup failed in MenuPage.initState: $e');
    }
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConstants.geminiApiKey,
    );
    _load();
    _loadAISuggestion();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      if (_getAll == null) {
        _cachedDishes.clear();
      } else {
        final list = await _getAll!.call();
        _cachedDishes
          ..clear()
          ..addAll(list);
      }
    } catch (e) {
      _cachedDishes.clear();
    }
    if (!mounted) return;
    setState(() => _loading = false);
  }

  Future<void> _refresh() async => _load();

  Future<void> _loadAISuggestion() async {
    if (!mounted) return;
    setState(() => _loadingAI = true);

    try {
      final dishNames = _cachedDishes.isEmpty
          ? 'No hay platillos registrados.'
          : 'Platillos actuales: ${_cachedDishes.take(5).map((e) => e.name).join(', ')}';

      final response = await _model.generateContent([
        Content.text(
          'En un restaurante con estos platillos: "$dishNames"'
          '\n\nSugiere 1-2 nuevos platillos que podrían complementar el menú actual. Sé específico con nombres y tipos de comida. Responde en español, máximo 2 líneas.',
        )
      ]);

      if (mounted) {
        setState(() {
          _aiSuggestion = response.text?.trim() ?? 'No hay sugerencias disponibles.';
          _loadingAI = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiSuggestion = 'No se pudo cargar las sugerencias de IA.';
          _loadingAI = false;
        });
      }
    }
  }

  String _formatCop(double usd) {
    final cop = (usd * AppConstants.usdToCop).round();
    final f = NumberFormat.simpleCurrency(locale: 'es_CO', decimalDigits: 0, name: 'COP');
    return f.format(cop);
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    required Color color,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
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

  Future<void> _onCreate() async {
    final res = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final nameCtrl = TextEditingController();
        final descCtrl = TextEditingController();
        final priceCtrl = TextEditingController();
        return Dialog(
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
                      color: Color(0xFF0F62FE),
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
                            Icons.restaurant_menu,
                            color: Color(0xFF0F62FE),
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Crear Platillo',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Agrega un nuevo platillo al menú',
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
                        // Campo Nombre
                        _buildInputField(
                          controller: nameCtrl,
                          icon: Icons.restaurant,
                          hint: 'Nombre del platillo',
                          color: const Color(0xFFFF6B35),
                        ),
                        const SizedBox(height: 16),

                        // Campo Descripción
                        _buildInputField(
                          controller: descCtrl,
                          icon: Icons.description,
                          hint: 'Descripción',
                          color: const Color(0xFF7C3AED),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Campo Precio
                        _buildInputField(
                          controller: priceCtrl,
                          icon: Icons.attach_money,
                          hint: 'Precio (COP)',
                          color: const Color(0xFF059669),
                          keyboardType: TextInputType.number,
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
                                  if (nameCtrl.text.isEmpty || descCtrl.text.isEmpty || priceCtrl.text.isEmpty) {
                                    return;
                                  }
                                  Navigator.of(ctx).pop({
                                    'name': nameCtrl.text,
                                    'description': descCtrl.text,
                                    'price': priceCtrl.text,
                                  });
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F62FE),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  elevation: 2,
                                  shadowColor: const Color(0xFF0F62FE).withValues(alpha: 0.4),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_circle_outline, size: 22),
                                    SizedBox(width: 8),
                                    Text(
                                      'Crear Platillo',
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

    if (res == null) return;

    final priceCop = double.tryParse(res['price'] ?? '') ?? 0.0;
    final priceUsd = priceCop / AppConstants.usdToCop;

    if (_create == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Funcionalidad no disponible')));
      return;
    }

    try {
      final created = await _create!.call(name: res['name']!, description: res['description']!, price: priceUsd);
      if (!mounted) return;
      setState(() => _cachedDishes.add(created));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Platillo "${created.name}" creado exitosamente')),
      );
    } catch (e) {
      // on failure, try a full reload
      await _refresh();
    }
  }

  Future<void> _onEdit(Dish d) async {
    final res = await showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        final nameCtrl = TextEditingController(text: d.name);
        final descCtrl = TextEditingController(text: d.description);
        final priceCtrl = TextEditingController(text: (d.price * AppConstants.usdToCop).round().toString());
        return Dialog(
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
                            Icons.edit_note,
                            color: Color(0xFF7C3AED),
                            size: 32,
                          ),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Editar Platillo',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Modifica la información del platillo',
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
                        // Campo Nombre
                        _buildInputField(
                          controller: nameCtrl,
                          icon: Icons.restaurant,
                          hint: 'Nombre del platillo',
                          color: const Color(0xFFFF6B35),
                        ),
                        const SizedBox(height: 16),

                        // Campo Descripción
                        _buildInputField(
                          controller: descCtrl,
                          icon: Icons.description,
                          hint: 'Descripción',
                          color: const Color(0xFF7C3AED),
                          maxLines: 3,
                        ),
                        const SizedBox(height: 16),

                        // Campo Precio
                        _buildInputField(
                          controller: priceCtrl,
                          icon: Icons.attach_money,
                          hint: 'Precio (COP)',
                          color: const Color(0xFF059669),
                          keyboardType: TextInputType.number,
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
                                  if (nameCtrl.text.isEmpty || descCtrl.text.isEmpty || priceCtrl.text.isEmpty) {
                                    return;
                                  }
                                  Navigator.of(ctx).pop({
                                    'name': nameCtrl.text,
                                    'description': descCtrl.text,
                                    'price': priceCtrl.text,
                                  });
                                },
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
                                      'Guardar Cambios',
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

    if (res == null) return;

    final priceCop = double.tryParse(res['price'] ?? '') ?? 0.0;
    final priceUsd = priceCop / AppConstants.usdToCop;

    if (_update == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Funcionalidad no disponible')));
      return;
    }

    try {
      final updated = await _update!.call(id: d.id, name: res['name']!, description: res['description']!, price: priceUsd);
      if (!mounted) return;
      setState(() {
        final idx = _cachedDishes.indexWhere((e) => e.id == updated.id);
        if (idx >= 0) _cachedDishes[idx] = updated;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Platillo "${updated.name}" actualizado exitosamente')),
      );
    } catch (e) {
      await _refresh();
    }
  }

  Future<void> _onDelete(Dish d) async {
    final ok = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('⚠️ Confirmar Eliminación'),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Text('¿Estás seguro de que deseas eliminar "${d.name}"?\n\nEsta acción no se puede deshacer.'),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Cancelar')),
        ElevatedButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFDC2626),
          ),
          child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));

    if (ok != true) return;

    if (_delete == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Funcionalidad no disponible')));
      return;
    }

    try {
      await _delete!.call(d.id);
      if (!mounted) return;
      setState(() => _cachedDishes.removeWhere((e) => e.id == d.id));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('✅ Platillo "${d.name}" eliminado exitosamente')),
      );
    } catch (e) {
      await _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍽️ Gestión de Menú'),
        elevation: 0,
        centerTitle: true,
        backgroundColor: const Color(0xFF0F62FE),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              _refresh();
              _loadAISuggestion();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Header con estadísticas
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F62FE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            const Icon(Icons.restaurant_menu, color: Colors.white, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              _cachedDishes.length.toString(),
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'Platillos',
                              style: TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                        Container(
                          width: 1,
                          height: 60,
                          color: Colors.white24,
                        ),
                        Column(
                          children: [
                            const Icon(Icons.attach_money, color: Colors.white, size: 32),
                            const SizedBox(height: 8),
                            Text(
                              _formatCop(_cachedDishes.fold(0.0, (sum, d) => sum + d.price)),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const Text(
                              'Valor Total',
                              style: TextStyle(color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Card de sugerencia de IA
                  if (_aiSuggestion.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        border: Border.all(color: Colors.green.shade300, width: 1.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb_outline, color: Colors.green.shade700, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Ideas de IA',
                                style: TextStyle(
                                  color: Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              if (_loadingAI) ...[
                                const Spacer(),
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation(Colors.green.shade700),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _aiSuggestion,
                            style: TextStyle(
                              color: Colors.green.shade900,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  // Lista de platillos
                  if (_cachedDishes.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(40),
                        child: Column(
                          children: [
                            Icon(Icons.restaurant_menu, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            const Text(
                              'No hay platillos',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Toca + para agregar',
                              style: TextStyle(color: Colors.grey.shade600),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._cachedDishes.map((d) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _buildDishCard(d),
                        )),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _onCreate,
        backgroundColor: const Color(0xFF0F62FE),
        tooltip: 'Agregar platillo',
        child: const Icon(Icons.add, size: 28),
      ),
    );
  }

  Widget _buildDishCard(Dish d) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F62FE).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.restaurant, color: Color(0xFF0F62FE), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        d.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        d.description,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF16A34A).withOpacity(0.3)),
                  ),
                  child: Text(
                    _formatCop(d.price),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF16A34A),
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      color: const Color(0xFF0F62FE),
                      onPressed: () => _onEdit(d),
                      tooltip: 'Editar',
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline),
                      color: const Color(0xFFDC2626),
                      onPressed: () => _onDelete(d),
                      tooltip: 'Eliminar',
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}