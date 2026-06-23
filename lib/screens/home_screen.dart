/// Tela inicial (Home) da aplicação didática.
///
/// Apresenta os três recursos de hardware como cartões navegáveis:
/// Câmera, GPS e Sensores. Cada cartão explica brevemente o conceito
/// e o plugin utilizado antes de navegar para a tela específica.
import 'package:flutter/material.dart';
import 'camera_screen.dart';
import 'gps_screen.dart';
import 'sensors_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Flutter: Câmera, GPS e Sensores'),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Cabeçalho didático ──────────────────────────────
              _HeaderCard(colorScheme: colorScheme),
              const SizedBox(height: 28),

              Text(
                'Recursos demonstrados',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),

              // ── Cards de cada recurso ───────────────────────────
              _ResourceCard(
                icon: Icons.camera_alt_rounded,
                label: 'Câmera',
                plugin: 'package: camera',
                channelType: 'MethodChannel → Future',
                description:
                    'Demonstra o fluxo de solicitação de permissão e a '
                    'inicialização do controlador de câmera. O plugin '
                    'camera usa a API CameraX do Android internamente.',
                color: const Color(0xFF0D47A1),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CameraScreen()),
                ),
              ),
              const SizedBox(height: 14),

              _ResourceCard(
                icon: Icons.location_on_rounded,
                label: 'GPS / Localização',
                plugin: 'package: geolocator',
                channelType: 'MethodChannel + EventChannel',
                description:
                    'Demonstra a solicitação de permissão de localização '
                    'e a diferença entre obter a posição uma vez (Future) '
                    'e monitorar o deslocamento continuamente (Stream).',
                color: const Color(0xFF1B5E20),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const GpsScreen()),
                ),
              ),
              const SizedBox(height: 14),

              _ResourceCard(
                icon: Icons.sensors_rounded,
                label: 'Sensores de Movimento',
                plugin: 'package: sensors_plus',
                channelType: 'EventChannel → Stream',
                description:
                    'Exibe em tempo real os dados do acelerômetro. '
                    'Sensores operam exclusivamente como fluxos contínuos '
                    '(EventChannel / Stream) pela alta frequência de dados.',
                color: const Color(0xFF4A148C),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SensorsScreen()),
                ),
              ),

              const SizedBox(height: 32),
              _ArchitectureNote(colorScheme: colorScheme),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Widgets internos
// ─────────────────────────────────────────────────────────────

/// Card do cabeçalho com contexto arquitetural da aula.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.school_rounded,
                  color: colorScheme.onPrimaryContainer, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Programação para\nDispositivos Móveis II',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Câmera, GPS e sensores não pertencem ao Flutter — '
            'pertencem ao sistema operacional (Android/iOS). '
            'O acesso ocorre via Plugins + Platform Channels.',
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onPrimaryContainer.withOpacity(0.85),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Card clicável para cada recurso de hardware.
class _ResourceCard extends StatelessWidget {
  const _ResourceCard({
    required this.icon,
    required this.label,
    required this.plugin,
    required this.channelType,
    required this.description,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String plugin;
  final String channelType;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: color.withOpacity(0.18),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.4), width: 1.2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: Colors.white, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 3),
                        _Chip(text: plugin, color: color),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded,
                      color: Colors.white54, size: 16),
                ],
              ),
              const SizedBox(height: 12),
              _Chip(text: '⚡ $channelType', color: color),
              const SizedBox(height: 10),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chip de rótulo técnico.
class _Chip extends StatelessWidget {
  const _Chip({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontFamily: 'monospace',
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Nota sobre arquitetura (Plugin vs Platform Channel).
class _ArchitectureNote extends StatelessWidget {
  const _ArchitectureNote({required this.colorScheme});
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline_rounded,
                  color: colorScheme.primary, size: 18),
              const SizedBox(width: 8),
              Text(
                'Nota Arquitetural',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            '• Plugin = interface pública em Dart (pubspec.yaml)\n'
            '• Platform Channel = "motor" interno Dart ↔ nativo\n'
            '• MethodChannel → Future (resposta única)\n'
            '• EventChannel → Stream (fluxo contínuo)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.white60,
              height: 1.7,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }
}
