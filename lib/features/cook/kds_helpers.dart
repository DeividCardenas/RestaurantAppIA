/// Helpers y utilidades para el sistema KDS (Kitchen Display System)
/// Contiene funciones reutilizables y constantes para el módulo del cocinero
library;

import 'package:flutter/material.dart';
import 'package:restaurant_app/core/constants.dart';

class KDSHelpers {
  /// Retorna el color basado en el estado del pedido
  static Color getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return Colors.orange;
      case AppConstants.statusInProgress:
        return Colors.blue;
      case AppConstants.statusReady:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  /// Retorna el emoji basado en el estado del pedido
  static String getStatusEmoji(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return '⏳';
      case AppConstants.statusInProgress:
        return '👨‍🍳';
      case AppConstants.statusReady:
        return '✅';
      default:
        return '❓';
    }
  }

  /// Retorna el texto del botón de acción basado en el estado
  static String getActionButtonText(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return 'Comenzar Preparación';
      case AppConstants.statusInProgress:
        return 'Marcar como Listo';
      default:
        return 'Listo para Servir';
    }
  }

  /// Retorna el icono del botón basado en el estado
  static IconData getActionButtonIcon(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return Icons.restaurant_menu;
      case AppConstants.statusInProgress:
        return Icons.check_circle;
      default:
        return Icons.check_circle;
    }
  }

  /// Genera un mensaje motivador basado en el número de pedidos pendientes
  static String getMotivationalMessage(int pendingCount, int inProgressCount) {
    if (pendingCount == 0 && inProgressCount == 0) {
      return '✨ ¡Cocina limpia! Descansa un poco.';
    }
    if (pendingCount > 10) {
      return '🔥 ¡Hora de acelerar! Vamo\'s con ánimo.';
    }
    if (pendingCount > 5) {
      return '⚡ Buen ritmo, sigue así.';
    }
    return '👍 Todo bajo control.';
  }

  /// Formatea un Duration en un string legible
  static String formatDuration(Duration duration) {
    if (duration.inSeconds < 60) {
      return '${duration.inSeconds}s';
    }
    if (duration.inMinutes < 60) {
      return '${duration.inMinutes}m ${duration.inSeconds % 60}s';
    }
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    return '${hours}h ${minutes}m';
  }

  /// Calcula el color del indicador de tiempo (rojo si es muy lento, verde si es rápido)
  static Color getTimeIndicatorColor(Duration avgTime, Duration completed) {
    if (completed.inMinutes >= avgTime.inMinutes * 1.5) {
      return Colors.red; // Muy lento
    }
    if (completed.inMinutes >= avgTime.inMinutes) {
      return Colors.orange; // Lento
    }
    return Colors.green; // Rápido
  }
}

/// Clase para manejar notificaciones sonoras
class NotificationSoundManager {
  static const String soundNewOrder = 'notification_new_order';
  static const String soundUrgentOrder = 'notification_urgent_order';
  static const String soundOrderReady = 'notification_order_ready';

  /// Retorna la descripción de cada sonido
  static String getSoundDescription(String soundType) {
    switch (soundType) {
      case soundNewOrder:
        return 'Nuevo pedido';
      case soundUrgentOrder:
        return 'Pedido urgente';
      case soundOrderReady:
        return 'Pedido listo';
      default:
        return 'Sonido';
    }
  }

  /// Determina si un pedido es urgente basado en el tiempo y cantidad
  static bool isUrgentOrder(int totalPendingOrders) {
    return totalPendingOrders > 3;
  }
}

/// Clase para gestionar configuraciones del modo activo
class ActiveModeConfig {
  static const double buttonHeight = 60.0;
  static const double buttonFontSize = 16.0;
  static const double largeButtonHeight = 80.0;
  static const double largeButtonFontSize = 18.0;

  static ThemeData getDarkTheme() {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF1a1a1a),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF2a2a2a),
        elevation: 0,
      ),
    );
  }
}
