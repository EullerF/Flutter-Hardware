/// Tela de demonstração do acesso à Câmera.
///
/// Ilustra didaticamente:
///  1. A necessidade de permissão de câmera (sistema operacional)
///  2. O fluxo de inicialização do CameraController
///  3. O uso de MethodChannel implícito via plugin `camera`
///  4. A importância do dispose() para liberar o hardware
///
/// Baseado em:
///  ZAMMETTI, F. Flutter na prática. São Paulo: Novatec, 2020.
///  MARINHO, L. H. Iniciando com Flutter Framework. Casa do Código, 2020.
library;

import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import '../widgets/concept_card.dart';
import '../widgets/permission_status_badge.dart';
import '../widgets/code_snippet.dart';

/// Estados possíveis da câmera nesta demonstração.
enum CameraState {
  /// Permissão ainda não solicitada.
  idle,

  /// Aguardando resposta do sistema operacional.
  requesting,

  /// Permissão concedida, câmera inicializando.
  initializing,

  /// Câmera pronta e preview ativo.
  ready,

  /// Permissão negada pelo usuário.
  denied,

  /// Permissão negada permanentemente (abrir Configurações).
  permanentlyDenied,

  /// Erro na inicialização do hardware.
  error,
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  CameraState _state = CameraState.idle;
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  String _errorMessage = '';
  PermissionStatus? _permissionStatus;

  @override
  void initState() {
    super.initState();
    // Observa mudanças no ciclo de vida do app (ex: usuário volta das
    // Configurações após conceder permissão).
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    // ⚠️ CRITICAL: liberar o hardware ao sair da tela.
    // Sem o dispose(), a câmera permanece alocada e outras
    // aplicações ficam impedidas de usá-la.
    WidgetsBinding.instance.removeObserver(this);
    _controller?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Reinicializa o controlador se o app voltou ao primeiro plano.
    if (state == AppLifecycleState.resumed && _state == CameraState.ready) {
      _initializeCamera();
    }
  }

  // ── Fluxo principal ─────────────────────────────────────────

  /// Passo 1: Solicitar permissão via permission_handler.
  /// Internamente, o plugin usa Platform Channel (MethodChannel)
  /// para consultar o sistema operacional Android/iOS.
  Future<void> _requestPermission() async {
    setState(() => _state = CameraState.requesting);

    final status = await Permission.camera.request();

    setState(() => _permissionStatus = status);

    switch (status) {
      case PermissionStatus.granted:
        await _initializeCamera();
      case PermissionStatus.denied:
        setState(() => _state = CameraState.denied);
      case PermissionStatus.permanentlyDenied:
        setState(() => _state = CameraState.permanentlyDenied);
      default:
        setState(() => _state = CameraState.denied);
    }
  }

  /// Passo 2: Inicializar o CameraController.
  /// availableCameras() → MethodChannel → Android CameraX API.
  Future<void> _initializeCamera() async {
    setState(() => _state = CameraState.initializing);

    try {
      // availableCameras() é uma chamada via MethodChannel:
      // Dart → Platform Channel → Kotlin (Android) → CameraX
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        setState(() {
          _state = CameraState.error;
          _errorMessage = 'Nenhuma câmera encontrada no dispositivo.';
        });
        return;
      }

      _controller = CameraController(
        _cameras.first,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      // initialize() → MethodChannel → CameraX.open()
      await _controller!.initialize();

      if (mounted) {
        setState(() => _state = CameraState.ready);
      }
    } on CameraException catch (e) {
      setState(() {
        _state = CameraState.error;
        _errorMessage = '${e.code}: ${e.description}';
      });
    }
  }

  /// Libera o controlador e volta ao estado inicial.
  Future<void> _releaseCamera() async {
    await _controller?.dispose();
    setState(() {
      _controller = null;
      _state = CameraState.idle;
    });
  }

  // ── Build ───────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Câmera'),
        actions: [
          if (_state == CameraState.ready)
            IconButton(
              icon: const Icon(Icons.stop_circle_outlined),
              tooltip: 'Liberar câmera (dispose)',
              onPressed: _releaseCamera,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status atual da permissão
            PermissionStatusBadge(
              resource: 'Câmera',
              status: _permissionStatus,
              cameraState: _state,
            ),
            const SizedBox(height: 20),

            // Preview ou painel de estado
            _buildCameraPanel(),
            const SizedBox(height: 24),

            // Conceitos didáticos
            ConceptCard(
              title: 'Plugin: camera',
              body: 'Mantido oficialmente pelo time do Flutter. '
                  'No Android, usa a API CameraX para compatibilidade '
                  'entre dispositivos. Cada operação (inicializar, '
                  'capturar foto, gravar vídeo) é uma chamada Future '
                  'via MethodChannel.',
              icon: Icons.extension_rounded,
              color: const Color(0xFF0D47A1),
            ),
            const SizedBox(height: 12),

            ConceptCard(
              title: 'Ciclo de vida crítico',
              body: 'O dispose() no CameraController é OBRIGATÓRIO. '
                  'Sem ele, o hardware permanece alocado, impedindo '
                  'outras apps de usar a câmera e drenando bateria. '
                  '(ZAMMETTI, 2020, p. 312)',
              icon: Icons.warning_amber_rounded,
              color: const Color(0xFFB71C1C),
            ),
            const SizedBox(height: 20),

            // Trecho de código ilustrativo
            const CodeSnippet(
              title: 'Exemplo: Inicialização',
              code: '''
// 1. Listar câmeras disponíveis (MethodChannel)
final cameras = await availableCameras();

// 2. Criar controlador
final controller = CameraController(
  cameras.first,
  ResolutionPreset.medium,
);

// 3. Inicializar (abre o hardware via CameraX)
await controller.initialize();

// 4. SEMPRE liberar ao sair
@override
void dispose() {
  controller.dispose(); // ← crítico!
  super.dispose();
}''',
            ),
          ],
        ),
      ),
    );
  }

  /// Painel central que muda conforme o estado da câmera.
  Widget _buildCameraPanel() {
    return Container(
      width: double.infinity,
      height: 280,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: switch (_state) {
          CameraState.idle => _PanelMessage(
              icon: Icons.camera_alt_outlined,
              title: 'Câmera não inicializada',
              subtitle: 'Toque no botão abaixo para solicitar permissão',
              action: ElevatedButton.icon(
                onPressed: _requestPermission,
                icon: const Icon(Icons.lock_open_rounded),
                label: const Text('Solicitar Permissão'),
              ),
            ),
          CameraState.requesting => const _PanelMessage(
              icon: Icons.hourglass_top_rounded,
              title: 'Aguardando resposta...',
              subtitle:
                  'O sistema operacional exibe o diálogo nativo de permissão',
            ),
          CameraState.initializing => const _PanelMessage(
              icon: Icons.settings_rounded,
              title: 'Inicializando câmera...',
              subtitle: 'CameraController.initialize() em execução',
            ),
          CameraState.ready => _controller != null &&
                  _controller!.value.isInitialized
              ? CameraPreview(_controller!)
              : const _PanelMessage(
                  icon: Icons.hourglass_empty,
                  title: 'Carregando preview...',
                  subtitle: '',
                ),
          CameraState.denied => _PanelMessage(
              icon: Icons.no_photography_rounded,
              title: 'Permissão negada',
              subtitle:
                  'O usuário recusou. A lógica deve tratar negações temporárias '
                  'e definitivas de forma diferente.',
              action: TextButton.icon(
                onPressed: _requestPermission,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ),
          CameraState.permanentlyDenied => _PanelMessage(
              icon: Icons.block_rounded,
              title: 'Permissão bloqueada',
              subtitle:
                  'Negação definitiva: necessário abrir Configurações do sistema.',
              action: ElevatedButton.icon(
                onPressed: openAppSettings,
                icon: const Icon(Icons.settings_rounded),
                label: const Text('Abrir Configurações'),
              ),
            ),
          CameraState.error => _PanelMessage(
              icon: Icons.error_outline_rounded,
              title: 'Erro',
              subtitle: _errorMessage,
              action: TextButton(
                onPressed: _requestPermission,
                child: const Text('Tentar novamente'),
              ),
            ),
        },
      ),
    );
  }
}

/// Widget auxiliar para mensagens de estado no painel.
class _PanelMessage extends StatelessWidget {
  const _PanelMessage({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.action,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white54, size: 48),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 20),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
