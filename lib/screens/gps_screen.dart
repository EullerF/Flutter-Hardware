/// Tela de demonstração do acesso ao GPS / Localização.
///
/// Ilustra didaticamente:
///  1. Os dois tipos de permissão de localização (foreground / background)
///  2. getCurrentPosition() → MethodChannel → Future (resposta única)
///  3. getPositionStream()  → EventChannel  → Stream (fluxo contínuo)
///  4. A diferença prática entre Future e Stream
///
/// Baseado em:
///  ZAMMETTI, F. Flutter na prática. São Paulo: Novatec, 2020.
///  MARINHO, L. H. Iniciando com Flutter Framework. Casa do Código, 2020.
library;

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../widgets/concept_card.dart';
import '../widgets/permission_status_badge.dart';
import '../widgets/code_snippet.dart';

/// Estados do GPS nesta demonstração.
enum GpsState {
  idle,
  requesting,
  denied,
  permanentlyDenied,
  loadingSingle,
  streaming,
  ready,
  error,
}

class GpsScreen extends StatefulWidget {
  const GpsScreen({super.key});

  @override
  State<GpsScreen> createState() => _GpsScreenState();
}

class _GpsScreenState extends State<GpsScreen> {
  GpsState _state = GpsState.idle;
  LocationPermission? _permission;
  Position? _currentPosition;
  StreamSubscription<Position>? _positionStream;
  final List<String> _streamLog = [];
  String _errorMessage = '';

  @override
  void dispose() {
    // Cancela o Stream ao sair — evita vazamento de memória e
    // mantém o GPS do dispositivo sem solicitações desnecessárias.
    _positionStream?.cancel();
    super.dispose();
  }

  // ── Fluxo de permissão ───────────────────────────────────────

  /// Solicita permissão de localização em primeiro plano (foreground).
  /// O Android exige declaração no AndroidManifest.xml.
  Future<void> _requestPermission() async {
    setState(() => _state = GpsState.requesting);

    // Verifica se o serviço de localização está ativo no dispositivo.
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _state = GpsState.error;
        _errorMessage = 'GPS desabilitado nas configurações do dispositivo.';
      });
      return;
    }

    // Verifica o estado atual da permissão.
    LocationPermission permission = await Geolocator.checkPermission();

    // Se negado, solicita ao sistema operacional.
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    setState(() => _permission = permission);

    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        setState(() => _state = GpsState.ready);
      case LocationPermission.denied:
        setState(() => _state = GpsState.denied);
      case LocationPermission.deniedForever:
        setState(() => _state = GpsState.permanentlyDenied);
      default:
        setState(() => _state = GpsState.denied);
    }
  }

  // ── MethodChannel: Future (posição única) ────────────────────

  /// getCurrentPosition() → MethodChannel → Future<Position>
  /// Pergunta única → resposta única → Future encerrado.
  Future<void> _getSinglePosition() async {
    setState(() {
      _state = GpsState.loadingSingle;
      _currentPosition = null;
    });

    try {
      // Esta chamada usa MethodChannel internamente:
      // Dart → Platform Channel → Android LocationManager / FusedLocationProvider
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      setState(() {
        _currentPosition = position;
        _state = GpsState.ready;
      });
    } catch (e) {
      setState(() {
        _state = GpsState.error;
        _errorMessage = e.toString();
      });
    }
  }

  // ── EventChannel: Stream (monitoramento contínuo) ────────────

  /// getPositionStream() → EventChannel → Stream<Position>
  /// Inscrição única → callbacks múltiplos até cancel().
  void _startStream() {
    setState(() {
      _streamLog.clear();
      _state = GpsState.streaming;
    });

    // O Stream usa EventChannel: o nativo faz "push" de eventos
    // sempre que a posição muda, sem que o Dart precise pedir.
    _positionStream = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 0, // disparar em qualquer mudança
      ),
    ).listen(
      (position) {
        setState(() {
          _currentPosition = position;
          _streamLog.insert(
            0,
            '${TimeOfDay.now().format(context)} → '
                '${position.latitude.toStringAsFixed(5)}, '
                '${position.longitude.toStringAsFixed(5)}',
          );
          // Mantém apenas os últimos 5 registros no log
          if (_streamLog.length > 5) _streamLog.removeLast();
        });
      },
      onError: (e) {
        setState(() {
          _state = GpsState.error;
          _errorMessage = e.toString();
        });
      },
    );
  }

  /// Para o monitoramento e cancela o Stream.
  void _stopStream() {
    _positionStream?.cancel();
    _positionStream = null;
    setState(() => _state = GpsState.ready);
  }

  // ── Build ────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final isStreaming = _state == GpsState.streaming;

    return Scaffold(
      appBar: AppBar(
        title: const Text('GPS / Localização'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge de permissão
            PermissionStatusBadge(
              resource: 'Localização',
              locationPermission: _permission,
              gpsState: _state,
            ),
            const SizedBox(height: 20),

            // Painel de coordenadas
            _buildCoordinatesPanel(),
            const SizedBox(height: 16),

            // Ações
            if (_state == GpsState.idle ||
                _state == GpsState.denied ||
                _state == GpsState.permanentlyDenied)
              _buildPermissionSection()
            else if (_state == GpsState.ready ||
                _state == GpsState.loadingSingle)
              _buildActionsSection()
            else if (isStreaming)
              _buildStreamSection(),

            const SizedBox(height: 24),

            // Conceitos didáticos
            ConceptCard(
              title: 'MethodChannel → Future',
              body: 'getCurrentPosition() é uma operação atômica. '
                  'O Dart envia uma mensagem via Platform Channel, '
                  'aguarda a resposta (await) e encerra. '
                  'Equivalente a "me dê a posição agora".',
              icon: Icons.swap_horiz_rounded,
              color: const Color(0xFF1B5E20),
            ),
            const SizedBox(height: 12),
            ConceptCard(
              title: 'EventChannel → Stream',
              body: 'getPositionStream() é um fluxo contínuo. '
                  'O nativo empurra (push) atualizações sempre que '
                  'a posição muda. Equivalente a "me avise sempre '
                  'que eu me mover". Requer cancel() ao dispose().',
              icon: Icons.stream_rounded,
              color: const Color(0xFF0D47A1),
            ),
            const SizedBox(height: 12),
            ConceptCard(
              title: 'Permissões: foreground vs background',
              body: 'Android moderno exige permissões distintas: '
                  '"whileInUse" (primeiro plano) e "always" '
                  '(segundo plano). Para rastreamento contínuo em '
                  'background, a permissão "always" é obrigatória.',
              icon: Icons.security_rounded,
              color: const Color(0xFFE65100),
            ),
            const SizedBox(height: 20),

            const CodeSnippet(
              title: 'Exemplo: Future vs Stream',
              code: '''
// MethodChannel → Future (resposta única)
final pos = await Geolocator.getCurrentPosition();
print("\${pos.latitude}, \${pos.longitude}");

// EventChannel → Stream (fluxo contínuo)
final sub = Geolocator.getPositionStream().listen((pos) {
  print("Atualização: \${pos.latitude}");
});

// SEMPRE cancelar o Stream ao sair
@override
void dispose() {
  sub.cancel(); // ← crítico!
  super.dispose();
}''',
            ),
          ],
        ),
      ),
    );
  }

  // ── Painéis auxiliares ───────────────────────────────────────

  Widget _buildCoordinatesPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1B5E20).withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF1B5E20).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                _state == GpsState.streaming
                    ? Icons.gps_fixed
                    : Icons.location_on_rounded,
                color: _state == GpsState.streaming
                    ? Colors.greenAccent
                    : Colors.white54,
                size: 22,
              ),
              const SizedBox(width: 10),
              Text(
                _state == GpsState.streaming
                    ? 'Stream ativo — recebendo eventos'
                    : 'Coordenadas GPS',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (_currentPosition != null) ...[
            _CoordRow('Latitude', _currentPosition!.latitude.toStringAsFixed(6)),
            _CoordRow(
                'Longitude', _currentPosition!.longitude.toStringAsFixed(6)),
            _CoordRow(
                'Altitude', '${_currentPosition!.altitude.toStringAsFixed(1)} m'),
            _CoordRow('Precisão',
                '±${_currentPosition!.accuracy.toStringAsFixed(1)} m'),
          ] else
            Text(
              _state == GpsState.loadingSingle
                  ? 'Aguardando sinal GPS...'
                  : 'Sem dados ainda. Solicite a permissão e use os botões abaixo.',
              style: const TextStyle(color: Colors.white54, fontSize: 13),
            ),

          // Log do Stream
          if (_streamLog.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Divider(color: Colors.white12),
            const SizedBox(height: 6),
            const Text(
              'Histórico do Stream:',
              style: TextStyle(
                  fontSize: 11,
                  color: Colors.white38,
                  fontFamily: 'monospace'),
            ),
            const SizedBox(height: 6),
            ..._streamLog.map(
              (entry) => Text(
                entry,
                style: const TextStyle(
                    fontSize: 11,
                    color: Colors.greenAccent,
                    fontFamily: 'monospace'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPermissionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_state == GpsState.permanentlyDenied)
          FilledButton.icon(
            onPressed: () => Geolocator.openAppSettings(),
            icon: const Icon(Icons.settings_rounded),
            label: const Text('Abrir Configurações do Sistema'),
          )
        else
          FilledButton.icon(
            onPressed: _requestPermission,
            icon: const Icon(Icons.lock_open_rounded),
            label: Text(_state == GpsState.requesting
                ? 'Aguardando...'
                : 'Solicitar Permissão de Localização'),
          ),
      ],
    );
  }

  Widget _buildActionsSection() {
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed:
                _state == GpsState.loadingSingle ? null : _getSinglePosition,
            icon: const Icon(Icons.my_location_rounded),
            label: const Text('Future\n(posição única)', textAlign: TextAlign.center),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1B5E20),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.icon(
            onPressed: _startStream,
            icon: const Icon(Icons.stream_rounded),
            label: const Text('Stream\n(contínuo)', textAlign: TextAlign.center),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0D47A1),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStreamSection() {
    return Center(
      child: OutlinedButton.icon(
        onPressed: _stopStream,
        icon: const Icon(Icons.stop_circle_outlined),
        label: const Text('Parar Stream (cancel())'),
      ),
    );
  }
}

/// Linha de coordenada formatada.
class _CoordRow extends StatelessWidget {
  const _CoordRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white38,
                fontFamily: 'monospace',
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.white,
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
