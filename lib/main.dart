/// Ponto de entrada da aplicação Flutter de demonstração didática.
///
/// Esta aplicação ilustra o fluxo de solicitação de permissões
/// para Câmera e GPS, demonstrando os conceitos de:
///   - Plugins nativos (camera, geolocator)
///   - Platform Channels (comunicação Dart ↔ nativo)
///   - MethodChannel (Future - resposta única)
///   - EventChannel (Stream - fluxo contínuo)
import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  // Garante que os bindings do Flutter estejam inicializados
  // antes de qualquer acesso a plugins nativos.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FlutterSensoresDemoApp());
}

/// Widget raiz da aplicação.
class FlutterSensoresDemoApp extends StatelessWidget {
  const FlutterSensoresDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter: Câmera, GPS e Sensores',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1565C0),
          brightness: Brightness.dark,
        ),
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
          titleLarge: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          bodyMedium: TextStyle(fontSize: 15, height: 1.5),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
