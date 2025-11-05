import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:get_it/get_it.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/domain/entities/order.dart' as domain;
import 'package:restaurant_app/domain/usecases/order_usecases.dart';
import 'dart:async';

class KdsPage extends StatefulWidget {
  const KdsPage({super.key});

  @override
  State<KdsPage> createState() => _KdsPageState();
}

class CompletedOrderStats {
  final String dishName;
  final int count;
  final Duration avgTime;

  CompletedOrderStats({
    required this.dishName,
    required this.count,
    required this.avgTime,
  });
}

class _KdsPageState extends State<KdsPage> {
  late final GetKitchenQueueUseCase _getQueue;
  late final UpdateOrderStatusUseCase _updateStatus;
  late GenerativeModel _model;

  List<domain.Order> _orders = [];
  final List<domain.Order> _completedOrders = [];
  bool _loading = false;
  String _aiTip = '';
  bool _loadingAI = false;
  bool _activeModeEnabled = false;
  bool _soundEnabled = true;
  int _currentTab = 0; // 0: Activos, 1: Modo Activo, 2: Historial
  String _aiPerformanceAnalysis = '';
  bool _loadingPerformance = false;
  Timer? _soundCheckTimer;
  int _lastOrderCount = 0;

  @override
  void initState() {
    super.initState();
    _getQueue = GetIt.I<GetKitchenQueueUseCase>();
    _updateStatus = GetIt.I<UpdateOrderStatusUseCase>();
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: AppConstants.geminiApiKey,
    );
    _refresh();
    _loadAITip();
    _startSoundNotificationCheck();
  }

  @override
  void dispose() {
    _soundCheckTimer?.cancel();
    super.dispose();
  }

  void _startSoundNotificationCheck() {
    _soundCheckTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_soundEnabled) {
        final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
        if (pendingCount > _lastOrderCount) {
          _playNotificationSound(isUrgent: pendingCount > 3);
          _lastOrderCount = pendingCount;
        } else if (pendingCount < _lastOrderCount) {
          _lastOrderCount = pendingCount;
        }
      }
    });
  }

  void _playNotificationSound({bool isUrgent = false}) {
    // Simular sonido (se puede mejorar con audio_players package)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(milliseconds: 500),
        backgroundColor: isUrgent ? Colors.red : Colors.orange,
        content: Row(
          children: [
            Icon(isUrgent ? Icons.warning : Icons.notifications_active, color: Colors.white),
            const SizedBox(width: 12),
            Text(isUrgent ? '🚨 PEDIDO URGENTE' : '🔔 Nuevo pedido'),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    setState(() => _loading = true);
    try {
      final list = await _getQueue();
      setState(() => _orders = list);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error cargando pedidos: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _advance(domain.Order o) async {
    // pendiente -> en preparación -> listo
    String next = o.status;
    if (o.status == AppConstants.statusPending) {
      next = AppConstants.statusInProgress;
    } else if (o.status == AppConstants.statusInProgress) next = AppConstants.statusReady;
    if (next == o.status) return; // nothing to do

    try {
      final updated = await _updateStatus(id: o.id, status: next);
      setState(() {
        final idx = _orders.indexWhere((x) => x.id == o.id);
        if (idx >= 0) {
          _orders[idx] = updated;
          
          // Si pasa a "LISTO", añadirlo al historial de completadas
          if (next == AppConstants.statusReady) {
            _completedOrders.add(updated);
            // Opcionalmente remover de la lista activa
            _orders.removeAt(idx);
          }
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error actualizando estado: $e')));
      }
    }
  }

  Future<void> _loadAITip() async {
    if (!mounted) return;
    setState(() => _loadingAI = true);

    try {
      final pendingCount = _orders.where((o) => o.status == AppConstants.statusPending).length;
      final inProgressCount = _orders.where((o) => o.status == AppConstants.statusInProgress).length;

      final response = await _model.generateContent([
        Content.text(
          'Eres un chef experimentado en una cocina de restaurante. Tenemos:\n'
          '- $pendingCount pedidos pendientes\n'
          '- $inProgressCount pedidos en preparación\n\n'
          'Dame un consejo breve (máximo 2 líneas) para optimizar la eficiencia en la cocina ahora. '
          'Sé práctico y enfócate en qué hacer AHORA. Responde en español.',
        )
      ]);

      if (mounted) {
        setState(() {
          _aiTip = response.text?.trim() ?? 'Mantén el ritmo y comunicate con el equipo.';
          _loadingAI = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiTip = '👨‍🍳 Prioriza los pedidos más antiguos primero.';
          _loadingAI = false;
        });
      }
    }
  }

  Future<void> _generatePerformanceAnalysis() async {
    if (!mounted) return;
    setState(() => _loadingPerformance = true);

    try {
      // Calcular estadísticas de órdenes completadas
      final List<CompletedOrderStats> stats = _calculateOrderStats();
      final totalCompleted = _completedOrders.length;
      final avgCompletionTime = _calculateAverageCompletionTime();

      String statsText = 'Órdenes completadas hoy: $totalCompleted\n';
      for (var stat in stats.take(5)) {
        statsText += '- ${stat.dishName}: ${stat.count} (promedio: ${stat.avgTime.inMinutes}m)\n';
      }

      final response = await _model.generateContent([
        Content.text(
          'Eres un analizador de desempeño de cocina. Analiza estos datos de hoy:\n'
          '$statsText\n'
          'Tiempo promedio de completación: ${avgCompletionTime.inMinutes} minutos\n\n'
          'Dame 3 insights breves sobre el rendimiento y qué mejorar. Sé motivador. Responde en español.',
        )
      ]);

      if (mounted) {
        setState(() {
          _aiPerformanceAnalysis = response.text?.trim() ?? 'Gran trabajo hoy! Mantén este ritmo.';
          _loadingPerformance = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _aiPerformanceAnalysis = '¡Excelente trabajo! Siguen mejorando. 🎉';
          _loadingPerformance = false;
        });
      }
    }
  }

  List<CompletedOrderStats> _calculateOrderStats() {
    final Map<String, List<Duration>> dishTimes = {};

    for (var order in _completedOrders) {
      final dishName = order.dishName ?? order.tableName ?? 'Desconocido';
      if (!dishTimes.containsKey(dishName)) {
        dishTimes[dishName] = [];
      }
      // Usar el tiempo real de preparación si está disponible
      final prepTime = order.preparationTime;
      if (prepTime != null) {
        dishTimes[dishName]!.add(prepTime);
      } else {
        // Fallback: usar un tiempo simulado basado en el hash del id
        final durationMs = order.id.hashCode % 3600000;
        dishTimes[dishName]!.add(Duration(milliseconds: durationMs));
      }
    }

    return dishTimes.entries
        .map((e) => CompletedOrderStats(
              dishName: e.key,
              count: e.value.length,
              avgTime: Duration(
                milliseconds: e.value.fold<int>(0, (sum, d) => sum + d.inMilliseconds) ~/ e.value.length,
              ),
            ))
        .toList()
        ..sort((a, b) => b.count.compareTo(a.count));
  }

  Duration _calculateAverageCompletionTime() {
    if (_completedOrders.isEmpty) return Duration.zero;

    int totalMs = 0;
    int count = 0;
    for (var order in _completedOrders) {
      final prepTime = order.preparationTime;
      if (prepTime != null) {
        totalMs += prepTime.inMilliseconds;
        count++;
      } else {
        // Fallback para órdenes sin tiempo real
        totalMs += order.id.hashCode % 3600000;
        count++;
      }
    }
    return count > 0 ? Duration(milliseconds: totalMs ~/ count) : Duration.zero;
  }

  String _getOrderDisplayName(domain.Order order) {
    // Prioridad: nombre del platillo > nombre de mesa > nombre del cliente > ID corto
    if (order.dishName != null && order.dishName!.isNotEmpty) {
      return order.dishName!;
    }
    if (order.tableName != null && order.tableName!.isNotEmpty) {
      return order.tableName!;
    }
    if (order.customerName != null && order.customerName!.isNotEmpty) {
      return order.customerName!;
    }
    return 'Pedido ${order.id.substring(0, 8).toUpperCase()}';
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _activeModeEnabled;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍳 Cocina - KDS'),
        centerTitle: true,
        backgroundColor: isDarkMode ? Colors.grey.shade900 : null,
        foregroundColor: isDarkMode ? Colors.white : null,
        actions: [
          // Toggle Sonido
          IconButton(
            onPressed: () {
              setState(() => _soundEnabled = !_soundEnabled);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  duration: const Duration(milliseconds: 800),
                  content: Text(_soundEnabled ? '🔔 Notificaciones activadas' : '🔇 Notificaciones desactivadas'),
                ),
              );
            },
            icon: Icon(_soundEnabled ? Icons.notifications_active : Icons.notifications_off),
            tooltip: 'Sonido de notificaciones',
          ),
          // Toggle Modo Activo
          IconButton(
            onPressed: () {
              setState(() => _activeModeEnabled = !_activeModeEnabled);
            },
            icon: Icon(_activeModeEnabled ? Icons.dark_mode : Icons.light_mode),
            tooltip: _activeModeEnabled ? 'Modo Normal' : 'Modo Servicio Activo',
          ),
          // Refresh
          IconButton(
            onPressed: () {
              _refresh();
              _loadAITip();
            },
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _refresh,
              child: DefaultTabController(
                length: 3,
                initialIndex: _currentTab,
                child: Column(
                  children: [
                    // Tab Bar
                    TabBar(
                      onTap: (index) {
                        setState(() => _currentTab = index);
                        if (index == 2) {
                          _generatePerformanceAnalysis();
                        }
                      },
                      tabs: [
                        Tab(text: 'Activos\n${_orders.length}', icon: const Icon(Icons.restaurant_menu)),
                        const Tab(text: 'Modo\nServicio', icon: Icon(Icons.fullscreen)),
                        Tab(text: 'Historial\n${_completedOrders.length}', icon: const Icon(Icons.history)),
                      ],
                    ),
                    // Tab Content
                    Expanded(
                      child: TabBarView(
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          // TAB 0: Vista Normal
                          _buildNormalView(),
                          // TAB 1: Modo Servicio Activo
                          _buildActiveModeView(),
                          // TAB 2: Historial
                          _buildHistoryView(),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNormalView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          // Card de IA con consejos
          if (_aiTip.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.red.shade400, Colors.red.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department, color: Colors.orange, size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Consejo del Chef IA',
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
                    _aiTip,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          // Estadísticas
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.orange.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          _orders.where((o) => o.status == AppConstants.statusPending).length.toString(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.orange),
                        ),
                        const Text('Pendientes', style: TextStyle(fontSize: 12, color: Colors.orange)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          _orders.where((o) => o.status == AppConstants.statusInProgress).length.toString(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const Text('En Preparación', style: TextStyle(fontSize: 12, color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          _orders.where((o) => o.status == AppConstants.statusReady).length.toString(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        const Text('Listos', style: TextStyle(fontSize: 12, color: Colors.green)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Lista de pedidos
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _orders.isEmpty
                ? const SizedBox(
                    height: 200,
                    child: Center(
                      child: Text('✨ No hay pedidos por ahora'),
                    ),
                  )
                : Column(
                    children: _orders.map((o) => _buildOrderCard(o)).toList(),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveModeView() {
    // Modo simplificado para servicio intenso
    final pendingOrders = _orders.where((o) => o.status == AppConstants.statusPending).toList();
    final inProgressOrders = _orders.where((o) => o.status == AppConstants.statusInProgress).toList();
    final readyOrders = _orders.where((o) => o.status == AppConstants.statusReady).toList();

    return Container(
      color: Colors.grey.shade900,
      child: _orders.isEmpty
          ? const Center(
              child: Text(
                '✨ Todas las órdenes completadas',
                style: TextStyle(color: Colors.white, fontSize: 18),
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  // Sección Pendientes - Botones GRANDES
                  if (pendingOrders.isNotEmpty)
                    Container(
                      color: Colors.grey.shade800,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '⏳ PENDIENTES (${pendingOrders.length})',
                            style: TextStyle(
                              color: Colors.orange.shade300,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...pendingOrders.map((o) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () => _advance(o),
                                    icon: const Icon(Icons.restaurant_menu, size: 28),
                                    label: Text(
                                      'COMENZAR: ${_getOrderDisplayName(o)}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                  // Sección En Preparación
                  if (inProgressOrders.isNotEmpty)
                    Container(
                      color: Colors.grey.shade900,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '👨‍🍳 EN PREPARACIÓN (${inProgressOrders.length})',
                            style: TextStyle(
                              color: Colors.blue.shade300,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...inProgressOrders.map((o) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: SizedBox(
                                  width: double.infinity,
                                  height: 60,
                                  child: ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () => _advance(o),
                                    icon: const Icon(Icons.check_circle, size: 28),
                                    label: Text(
                                      'LISTO: ${_getOrderDisplayName(o)}',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                  // Sección Listos
                  if (readyOrders.isNotEmpty)
                    Container(
                      color: Colors.grey.shade800,
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '✅ LISTOS (${readyOrders.length})',
                            style: TextStyle(
                              color: Colors.green.shade300,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...readyOrders.map((o) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade900,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: Colors.green, width: 2),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle, color: Colors.green, size: 28),
                                      const SizedBox(width: 16),
                                      Text(
                                        _getOrderDisplayName(o),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )),
                        ],
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildHistoryView() {
    if (_completedOrders.isEmpty && !_loadingPerformance) {
      return const Center(
        child: Text('📋 Sin órdenes completadas aún'),
      );
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          // Card de Análisis de IA
          if (_aiPerformanceAnalysis.isNotEmpty)
            Container(
              margin: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.purple.shade400, Colors.purple.shade600],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.analytics, color: Colors.white, size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Análisis de Rendimiento IA',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (_loadingPerformance)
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
                    _aiPerformanceAnalysis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          // Estadísticas Generales
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          _completedOrders.length.toString(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                        const Text('Completadas', style: TextStyle(fontSize: 12, color: Colors.green)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.blue.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        Text(
                          '${_calculateAverageCompletionTime().inMinutes}m',
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                        ),
                        const Text('Promedio', style: TextStyle(fontSize: 12, color: Colors.blue)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Platos Más Repetidos
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Platos Repetidos Hoy 🔄',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ..._calculateOrderStats().map((stat) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  stat.dishName,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                Text(
                                  'Promedio: ${stat.avgTime.inMinutes}m',
                                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                                ),
                              ],
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              child: Text(
                                '${stat.count}x',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildOrderCard(domain.Order o) {
    final statusColor = o.status == AppConstants.statusPending
        ? Colors.orange
        : o.status == AppConstants.statusInProgress
            ? Colors.blue
            : Colors.green;
    final statusEmoji = o.status == AppConstants.statusPending
        ? '⏳'
        : o.status == AppConstants.statusInProgress
            ? '👨‍🍳'
            : '✅';

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 3,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: statusColor,
              width: 5,
            ),
          ),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    statusEmoji,
                    style: const TextStyle(fontSize: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _getOrderDisplayName(o),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Row(
                          children: [
                            if (o.tableName != null && o.tableName!.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: Text(
                                  o.tableName!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            if (o.quantity != null && o.quantity! > 1)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade100,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '${o.quantity}x',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.orange.shade700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: Text(
                      o.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  if (o.status == AppConstants.statusPending)
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _advance(o),
                        icon: const Icon(Icons.restaurant_menu, size: 18),
                        label: const Text('Comenzar Preparación'),
                      ),
                    ),
                  if (o.status == AppConstants.statusInProgress)
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: () => _advance(o),
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('Marcar como Listo'),
                      ),
                    ),
                  if (o.status == AppConstants.statusReady)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(0.1),
                        border: Border.all(color: Colors.green, width: 1.5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Listo para Servir',
                            style: TextStyle(
                              color: Colors.green,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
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
