/// Configuración y constantes del Sistema KDS
/// Personaliza aquí los parámetros del sistema
library;

class KDSConfig {
  /// Intervalo de revisión de notificaciones sonoras (en segundos)
  static const int SOUND_CHECK_INTERVAL = 2;

  /// Número mínimo de pedidos pendientes para considerar urgente
  static const int URGENT_ORDER_THRESHOLD = 3;

  /// Altura de los botones en modo normal
  static const double BUTTON_HEIGHT_NORMAL = 48.0;

  /// Altura de los botones en modo servicio activo
  static const double BUTTON_HEIGHT_ACTIVE = 60.0;

  /// Duración del SnackBar de notificación
  static const Duration NOTIFICATION_DURATION = Duration(milliseconds: 500);

  /// Número máximo de platos a mostrar en historial
  static const int MAX_STATS_DISPLAY = 5;

  /// Colores personalizables
  static const Map<String, String> Colors = {
    'darkBackground': '#1a1a1a',
    'darkSectionBackground': '#2a2a2a',
    'urgentOrderColor': '#FF6B6B',
    'normalOrderColor': '#FFA500',
    'inProgressColor': '#2196F3',
    'readyColor': '#4CAF50',
  };

  /// Prompts personalizables para IA
  static const Map<String, String> Prompts = {
    'chefAdvice': '''Eres un chef experimentado en una cocina de restaurante. Tenemos:
- {pendingCount} pedidos pendientes
- {inProgressCount} pedidos en preparación

Dame un consejo breve (máximo 2 líneas) para optimizar la eficiencia en la cocina ahora. 
Sé práctico y enfócate en qué hacer AHORA. Responde en español.''',
    
    'performanceAnalysis': '''Eres un analizador de desempeño de cocina. Analiza estos datos de hoy:
{statsText}

Tiempo promedio de completación: {avgTime} minutos

Dame 3 insights breves sobre el rendimiento y qué mejorar. Sé motivador. Responde en español.''',
  };

  /// Mensajes motivadores
  static const Map<String, String> MotivationalMessages = {
    'noOrders': '✨ ¡Cocina limpia! Descansa un poco.',
    'manyOrders': '🔥 ¡Hora de acelerar! Vamo\'s con ánimo.',
    'moderateOrders': '⚡ Buen ritmo, sigue así.',
    'normal': '👍 Todo bajo control.',
    'fastDay': '🚀 ¡Excelente velocidad hoy!',
    'slowDay': '💪 Vamos a mejorar el ritmo.',
  };

  /// Emojis para estados
  static const Map<String, String> StatusEmojis = {
    'pending': '⏳',
    'inProgress': '👨‍🍳',
    'ready': '✅',
    'default': '❓',
  };

  /// Tiempos de referencia para evaluación (en minutos)
  static const Map<String, int> ReferenceTimings = {
    'veryFast': 5,    // Menor a 5 minutos
    'fast': 10,       // 5-10 minutos
    'normal': 15,     // 10-15 minutos
    'slow': 20,       // 15-20 minutos
    'verySlow': 25,   // Mayor a 20 minutos
  };

  /// Configuración de efectos visuales
  static const Map<String, dynamic> VisualEffects = {
    'enableAnimations': true,
    'enableGradients': true,
    'cardElevation': 3.0,
    'borderRadius': 12.0,
    'borderRadiusSmall': 8.0,
    'borderRadiusMini': 6.0,
  };

  /// Configuración de audio
  static const Map<String, dynamic> AudioConfig = {
    'enableSound': true,
    'volumeNormal': 0.7,
    'volumeUrgent': 1.0,
    'soundDurationMs': 500,
  };

  /// Configuración de analytics
  static const Map<String, dynamic> AnalyticsConfig = {
    'trackOrderCompletion': true,
    'trackModeUsage': true,
    'trackSoundNotifications': true,
    'sendToServer': false, // Cambiar a true cuando esté listo
  };

  /// Obtiene mensaje motivador basado en contexto
  static String getMotivationalMessage(int pending, int inProgress) {
    if (pending == 0 && inProgress == 0) {
      return MotivationalMessages['noOrders']!;
    }
    if (pending > 10) {
      return MotivationalMessages['manyOrders']!;
    }
    if (pending > 5) {
      return MotivationalMessages['moderateOrders']!;
    }
    return MotivationalMessages['normal']!;
  }

  /// Obtiene recomendación de color basada en tiempo
  static String getTimeRecommendation(int minutes) {
    if (minutes <= ReferenceTimings['veryFast']!) {
      return '🟢 Muy Rápido';
    } else if (minutes <= ReferenceTimings['fast']!) {
      return '🟢 Rápido';
    } else if (minutes <= ReferenceTimings['normal']!) {
      return '🟡 Normal';
    } else if (minutes <= ReferenceTimings['slow']!) {
      return '🟠 Lento';
    } else {
      return '🔴 Muy Lento';
    }
  }

  /// Validaciones
  static bool isValidOrderStatus(String status) {
    return ['pendiente', 'en preparación', 'listo', 'entregado', 'pagado']
        .contains(status.toLowerCase());
  }

  static bool isValidTab(int tabIndex) {
    return tabIndex >= 0 && tabIndex < 3;
  }

  static bool isSoundThresholdMet(int currentPending, int lastPending) {
    return currentPending > lastPending;
  }
}

/// Configuración de animaciones
class AnimationConfig {
  static const Duration transitionDuration = Duration(milliseconds: 300);
  static const Duration fadeDuration = Duration(milliseconds: 200);
  static const Duration slideDuration = Duration(milliseconds: 400);
}

/// Configuración de responsive design
class ResponsiveConfig {
  /// Breakpoints de pantalla (en píxeles)
  static const int mobileMaxWidth = 480;
  static const int tabletMinWidth = 481;
  static const int tabletMaxWidth = 768;
  static const int desktopMinWidth = 769;

  static bool isMobile(double screenWidth) => screenWidth <= mobileMaxWidth;
  static bool isTablet(double screenWidth) =>
      screenWidth > tabletMinWidth && screenWidth <= tabletMaxWidth;
  static bool isDesktop(double screenWidth) => screenWidth >= desktopMinWidth;

  /// Padding responsivo
  static double getResponsivePadding(double screenWidth) {
    if (isMobile(screenWidth)) return 12.0;
    if (isTablet(screenWidth)) return 16.0;
    return 24.0;
  }

  /// Tamaño de fuente responsivo
  static double getResponsiveFontSize(double screenWidth, double baseSize) {
    if (isMobile(screenWidth)) return baseSize * 0.9;
    if (isDesktop(screenWidth)) return baseSize * 1.1;
    return baseSize;
  }
}

/// Configuración de base de datos local para caché
class CacheConfig {
  static const String sharedPrefixKDS = 'kds_';
  static const String keyLastOrders = '${sharedPrefixKDS}last_orders';
  static const String keyCompletedToday = '${sharedPrefixKDS}completed_today';
  static const String keyUserPreferences = '${sharedPrefixKDS}user_prefs';
  static const String keySoundEnabled = '${sharedPrefixKDS}sound_enabled';
  static const String keyActiveModeEnabled = '${sharedPrefixKDS}active_mode';
  
  /// Duración de caché (en horas)
  static const int cacheExpirationHours = 8;
}

/// Configuración de errores y fallbacks
class ErrorHandlingConfig {
  static const String errorGeneric = 'Ocurrió un error inesperado';
  static const String errorLoadingOrders = 'Error al cargar los pedidos';
  static const String errorUpdatingStatus = 'Error al actualizar el estado';
  static const String errorAIService = 'Error al contactar el servicio de IA';
  
  static const Map<String, String> ErrorMessages = {
    'network_error': 'Verificar conexión a internet',
    'server_error': 'Error del servidor, reintentando...',
    'ai_error': 'Servicio de IA no disponible',
    'database_error': 'Error en base de datos local',
  };

  static const Map<String, String> FallbackMessages = {
    'aiTip': '👨‍🍳 Prioriza los pedidos más antiguos primero.',
    'performance': '¡Excelente trabajo! Siguen mejorando. 🎉',
    'motivational': '💪 Vamos que se puede!',
  };
}
