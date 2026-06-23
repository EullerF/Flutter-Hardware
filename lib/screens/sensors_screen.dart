/// Tela de demonstração dos Sensores de Movimento.
///
/// Ilustra didaticamente:
///  1. O plugin sensors_plus e os sensores disponíveis
///  2. Sensores operam EXCLUSIVAMENTE via Stream (EventChannel)
///  3. A diferença entre acelerômetro bruto e linear (sem gravidade)
///  4. Importância do cancelamento do Stream ao dispose()
///
/// Baseado em:
///  ZAMMETTI, F. Flutter na prática. São Paulo: Novatec, 2020.
///  MARINHO, L. H. Iniciando com Flutter Framework. Casa do Código, 2020.
library;

import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../widgets/concept_card.dart';
import '../widgets/code_snippet.dart';

class SensorsScreen extends StatefulWidget {
  const SensorsScreen({super.key});

  @override
  State<SensorsScreen> createState() => _SensorsScreenState();
}

class _SensorsScreenState extends State<SensorsScreen> {
  // Subscriptions dos Streams — devem ser canceladas no dispose()
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<UserAccelerometerEvent>? _userAccelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  // Valores atuais dos sensores
  AccelerometerEvent? _accel;
  UserAccelerometerEvent? _userAccel;
  GyroscopeEvent? _gyro;

  bool _isListening = false;

  @override
  void dispose() {
    // Cancela TODOS os Streams ativos para liberar o hardware.
    _accelSub?.cancel();
    _userAccelSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  void _startListening() {
    setState(() => _isListening = true);

    // Acelerômetro COM gravidade (EventChannel → Stream<AccelerometerEvent>)
    // Inclui a aceleração da gravidade (~9.8 m/s² no eixo Z)
    _accelSub = accelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) => setState(() => _accel = event));

    // Acelerômetro SEM gravidade (EventChannel → Stream<UserAccelerometerEvent>)
    // Filtra a gravidade — reflete apenas movimento do usuário
    _userAccelSub = userAccelerometerEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) => setState(() => _userAccel = event));

    // Giroscópio (EventChannel → Stream<GyroscopeEvent>)
    // Mede velocidade angular em rad/s nos 3 eixos
    _gyroSub = gyroscopeEventStream(
      samplingPeriod: SensorInterval.normalInterval,
    ).listen((event) => setState(() => _gyro = event));
  }

  void _stopListening() {
    _accelSub?.cancel();
    _userAccelSub?.cancel();
    _gyroSub?.cancel();
    _accelSub = null;
    _userAccelSub = null;
    _gyroSub = null;
    setState(() {
      _isListening = false;
      _accel = null;
      _userAccel = null;
      _gyro = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensores de Movimento'),
        actions: [
          Switch(
            value: _isListening,
            onChanged: (v) => v ? _startListening() : _stopListening(),
            thumbIcon: WidgetStateProperty.all(
              Icon(_isListening ? Icons.sensors : Icons.sensors_off,
                  size: 16),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nota: sensores NÃO requerem permissão em tempo de execução
            _buildNoPermissionNote(),
            const SizedBox(height: 20),

            if (!_isListening)
              _buildStartPrompt()
            else ...[
              _SensorCard(
                title: 'Acelerômetro (com gravidade)',
                subtitle: 'accelerometerEventStream()',
                description: 'Inclui ~9.8 m/s² da gravidade terrestre no eixo Z. '
                    'Dispositivo parado → Z ≈ 9.8',
                x: _accel?.x,
                y: _accel?.y,
                z: _accel?.z,
                color: const Color(0xFF4A148C),
                unit: 'm/s²',
              ),
              const SizedBox(height: 14),
              _SensorCard(
                title: 'Acelerômetro Linear (sem gravidade)',
                subtitle: 'userAccelerometerEventStream()',
                description: 'Filtra a gravidade. Dispositivo em repouso → '
                    'X, Y, Z ≈ 0. Mede apenas o movimento do usuário.',
                x: _userAccel?.x,
                y: _userAccel?.y,
                z: _userAccel?.z,
                color: const Color(0xFF1A237E),
                unit: 'm/s²',
              ),
              const SizedBox(height: 14),
              _SensorCard(
                title: 'Giroscópio',
                subtitle: 'gyroscopeEventStream()',
                description: 'Mede velocidade angular em radianos por segundo. '
                    'Casos de uso: bússola, jogos, realidade aumentada.',
                x: _gyro?.x,
                y: _gyro?.y,
                z: _gyro?.z,
                color: const Color(0xFF006064),
                unit: 'rad/s',
              ),
            ],
            const SizedBox(height: 24),

            ConceptCard(
              title: 'Por que apenas Stream?',
              body: 'Sensores geram dezenas de eventos por segundo '
                  '(alta frequência). Usar Future/MethodChannel seria '
                  'ineficiente — o padrão EventChannel (Stream) é o '
                  'único adequado para dados contínuos de hardware.',
              icon: Icons.speed_rounded,
              color: const Color(0xFF4A148C),
            ),
            const SizedBox(height: 12),
            ConceptCard(
              title: 'Sensores não requerem permissão',
              body: 'Diferentemente de câmera e GPS, os sensores de '
                  'movimento (acelerômetro e giroscópio) não exigem '
                  'declaração de permissão no Android. O acesso é '
                  'direto — basta assinar o Stream.',
              icon: Icons.no_encryption_gmailerrorred_rounded,
              color: const Color(0xFF1B5E20),
            ),
            const SizedBox(height: 20),

            const CodeSnippet(
              title: 'Exemplo: Assinar sensores',
              code: '''
// EventChannel → Stream (alta frequência)
final sub = accelerometerEventStream().listen((event) {
  print("X: \${event.x}, Y: \${event.y}, Z: \${event.z}");
});

// Com gravidade → device parado: Z ≈ 9.8
// Sem gravidade → device parado: X, Y, Z ≈ 0

// SEMPRE cancelar ao dispose
@override
void dispose() {
  sub.cancel();
  super.dispose();
}''',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoPermissionNote() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20).withOpacity(0.2),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.check_circle_outline,
              color: Colors.greenAccent, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Sensores de movimento não requerem permissão em tempo de execução no Android.',
              style: TextStyle(
                fontSize: 12,
                color: Colors.green.shade200,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartPrompt() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF4A148C).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF4A148C).withOpacity(0.4)),
      ),
      child: Column(
        children: [
          const Icon(Icons.sensors_off_rounded, color: Colors.white38, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Sensores desligados',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Use o botão no topo para assinar os Streams\ndo acelerômetro e giroscópio.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54, fontSize: 13),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _startListening,
            icon: const Icon(Icons.sensors_rounded),
            label: const Text('Iniciar Leitura dos Sensores'),
          ),
        ],
      ),
    );
  }
}

/// Card de exibição de um sensor com eixos X, Y, Z.
class _SensorCard extends StatelessWidget {
  const _SensorCard({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.x,
    required this.y,
    required this.z,
    required this.color,
    required this.unit,
  });

  final String title;
  final String subtitle;
  final String description;
  final double? x;
  final double? y;
  final double? z;
  final Color color;
  final String unit;

  @override
  Widget build(BuildContext context) {
    // Magnitude do vetor para mostrar "intensidade" visual
    final magnitude = (x != null && y != null && z != null)
        ? math.sqrt(x! * x! + y! * y! + z! * z!)
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white38,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _AxisValue('X', x, unit)),
              Expanded(child: _AxisValue('Y', y, unit)),
              Expanded(child: _AxisValue('Z', z, unit)),
            ],
          ),
          const SizedBox(height: 10),
          // Barra de magnitude visual
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (magnitude / 20).clamp(0.0, 1.0),
              backgroundColor: Colors.white12,
              color: color,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white38,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _AxisValue extends StatelessWidget {
  const _AxisValue(this.axis, this.value, this.unit);
  final String axis;
  final double? value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          axis,
          style: const TextStyle(
            fontSize: 11,
            color: Colors.white38,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value != null ? value!.toStringAsFixed(2) : '--',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          unit,
          style: const TextStyle(fontSize: 9, color: Colors.white38),
        ),
      ],
    );
  }
}

void _startListening() {
  _accelSub = accelerometerEventStream().listen(
    (event) => setState(() => _accel = event),
  );
  _userAccelSub = userAccelerometerEventStream().listen(
    (event) => setState(() => _userAccel = event),
  );
  _gyroSub = gyroscopeEventStream().listen(
    (event) => setState(() => _gyro = event),
  );
}

void _stopListening() {
  _accelSub?.cancel();
  _userAccelSub?.cancel();
  _gyroSub?.cancel();
}

