import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:restaurant_app/core/constants.dart';

class ManagerHomePage extends StatefulWidget {
  const ManagerHomePage({super.key});

  @override
  State<ManagerHomePage> createState() => _ManagerHomePageState();
}

class _ManagerHomePageState extends State<ManagerHomePage> {
  late String _tip;
  bool _loading = true;
  late GenerativeModel _model;

  @override
  void initState() {
    super.initState();
    _tip = 'Cargando consejo...';
    _initializeModel();
    _loadTip();
  }

  void _initializeModel() {
    final apiKey = AppConstants.geminiApiKey;
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
    );
  }

  Future<void> _loadTip() async {
    if (!mounted) return;
    
    setState(() {
      _loading = true;
      _tip = 'Cargando consejo...';
    });

    try {
      final response = await _model.generateContent([
        Content.text(
          'Dame un consejo breve (máximo 2 líneas) para mejorar la operación de un restaurante. '
          'Cada consejo debe ser único y diferente. Responde en español. NO incluyas numeración, viñetas ni emojis.',
        )
      ]);

      if (mounted) {
        setState(() {
          _tip = response.text?.trim() ?? 'No se pudo obtener el consejo.';
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _tip = 'Error al conectar con IA: ${e.toString()}. Intenta de nuevo.';
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bienvenido, Gerente',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Controla tu restaurante desde aquí',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
          const SizedBox(height: 24),
          // Card de IA
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.blue.shade600]),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.lightbulb, color: Colors.amber, size: 24),
                        const SizedBox(width: 12),
                        Text('Consejo IA', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (!_loading)
                      IconButton(
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        onPressed: _loadTip,
                        tooltip: 'Obtener otro consejo',
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_loading)
                  const SizedBox(height: 20, child: Center(child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation(Colors.white))))
                else
                  Text(_tip, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5)),
              ],
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
