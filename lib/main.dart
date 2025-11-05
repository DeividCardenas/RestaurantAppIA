import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:restaurant_app/app.dart';
import 'package:restaurant_app/core/constants.dart';
import 'package:restaurant_app/injection_container.dart' as di;

Future<void> main() async {
  // 1. Asegurar que Flutter esté inicializado
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Inicializar Supabase (usando tus constants)
  await Supabase.initialize(
    url: AppConstants.supabaseUrl,
    anonKey: AppConstants.supabaseAnonKey,
  );

  // 3. Inicializar GetIt (injection_container)
  await di.init();

  // 4. Correr la aplicación
  runApp(const MyApp());
}