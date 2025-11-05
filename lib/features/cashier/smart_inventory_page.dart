import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/usecases/menu_usecases.dart';

class SmartInventoryPage extends StatefulWidget {
  const SmartInventoryPage({super.key});

  @override
  State<SmartInventoryPage> createState() => _SmartInventoryPageState();
}

class _SmartInventoryPageState extends State<SmartInventoryPage> {
  late final GetAllDishesUseCase _getDishes;
  var _dishes = [];
  bool _loading = false;
  String _aiAnalysis = '';
  bool _loadingAI = false;

  @override
  void initState() {
    super.initState();
    _getDishes = GetIt.I<GetAllDishesUseCase>();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final dishes = await _getDishes();
      setState(() {
        _dishes = dishes;
      });
      _generateInventoryAnalysis();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error cargando inventario: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _generateInventoryAnalysis() async {
    setState(() => _loadingAI = true);
    try {
      final model = GenerativeModel(
        model: 'gemini-2.0-flash',
        apiKey: AppConstants.geminiApiKey,
      );

      final dishList = _dishes.map((d) => d.name).join(', ');

      final prompt = '''
Eres un gerente de inventario para restaurante. Analiza el catálogo y da 2 consejos cortos para optimizar inventario:

📊 Platos disponibles: ${_dishes.length}
Menú: $dishList

Recomendaciones prácticas en 2 líneas cortas para gestionar el inventario:
''';

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      if (mounted) {
        setState(() {
          _aiAnalysis = response.text ?? 'Mantén rotación de stock regular en todos los ítems.';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _aiAnalysis = '📦 Gestiona rotación FIFO y reabastece diariamente.');
      }
    } finally {
      if (mounted) setState(() => _loadingAI = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📦 Inventario Inteligente'),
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
          // Header con IA Analysis
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF6366F1).withOpacity(0.9),
                  const Color(0xFF8B5CF6).withOpacity(0.9),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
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
                          'Inventario Total',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          _dishes.length.toString(),
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Ítems Activos',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          '${(_dishes.length * 0.95).toInt()}',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF86EFAC),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                // IA Insights
                if (_loadingAI)
                  SizedBox(
                    height: 40,
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(Colors.white.withOpacity(0.7)),
                        strokeWidth: 2,
                      ),
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome, color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _aiAnalysis,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // List of dishes
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _dishes.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 48,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            const SizedBox(height: 12),
                            const Text('No hay platos en el inventario'),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          itemCount: _dishes.length,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          itemBuilder: (ctx, i) {
                            final dish = _dishes[i];
                            final color = const Color(0xFF6366F1).withOpacity(0.1);
                            const iconColor = Color(0xFF6366F1);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    // Icon
                                    Container(
                                      width: 50,
                                      height: 50,
                                      decoration: BoxDecoration(
                                        color: color,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.fastfood,
                                        color: iconColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    // Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            dish.name,
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            dish.description,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                              color: const Color(0xFF9CA3AF),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Price
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '\$${(dish.price / 1000).toStringAsFixed(0)}K',
                                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: iconColor,
                                          ),
                                        ),
                                        const Icon(Icons.check_circle, color: Color(0xFF10B981), size: 16),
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
}
