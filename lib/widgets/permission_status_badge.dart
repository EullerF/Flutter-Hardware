/// Widget que exibe o status atual da permissão de forma visual.
///
/// Usado nas telas de Câmera e GPS para mostrar em tempo real
/// qual é o estado da permissão concedida pelo sistema operacional.
library;

import 'package:flutter/material.dart';
import 'package:camera/camera.dart' show CameraState;
import 'package:geolocator/geolocator.dart';
import '../screens/camera_screen.dart' show CameraState;

/// Badge que exibe o status de permissão com cor semântica.
class PermissionStatusBadge extends StatelessWidget {
  const PermissionStatusBadge({
    super.key,
    required this.resource,
    this.status,
    this.locationPermission,
    this.cameraState,
    this.gpsState,
  });

  final String resource;

  // Para câmera (permission_handler)
  final dynamic status;
  final CameraState? cameraState;

  // Para GPS (geolocator)
  final LocationPermission? locationPermission;
  final dynamic gpsState;

  @override
  Widget build(BuildContext context) {
    final info = _resolveInfo();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: info.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: info.color.withOpacity(0.5)),
      ),
      child: Row(
        children: [
          Icon(info.icon, color: info.color, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Permissão: $resource',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white54,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  info.label,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: info.color,
                  ),
                ),
              ],
            ),
          ),
          // Chip técnico com o nome da constante de permissão
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: info.color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              info.technical,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white70,
                fontFamily: 'monospace',
              ),
            ),
          ),
        ],
      ),
    );
  }

  _BadgeInfo _resolveInfo() {
    // Câmera
    if (cameraState != null) {
      return switch (cameraState!) {
        CameraState.idle => _BadgeInfo(
            label: 'Não solicitada',
            technical: 'idle',
            icon: Icons.lock_outline_rounded,
            color: Colors.white38,
          ),
        CameraState.requesting => _BadgeInfo(
            label: 'Aguardando diálogo nativo...',
            technical: 'requesting',
            icon: Icons.hourglass_top_rounded,
            color: Colors.amber,
          ),
        CameraState.initializing || CameraState.ready => _BadgeInfo(
            label: 'Concedida',
            technical: 'granted',
            icon: Icons.check_circle_rounded,
            color: Colors.greenAccent,
          ),
        CameraState.denied => _BadgeInfo(
            label: 'Negada (temporária)',
            technical: 'denied',
            icon: Icons.cancel_rounded,
            color: Colors.orangeAccent,
          ),
        CameraState.permanentlyDenied => _BadgeInfo(
            label: 'Negada permanentemente',
            technical: 'permanentlyDenied',
            icon: Icons.block_rounded,
            color: Colors.redAccent,
          ),
        _ => _BadgeInfo(
            label: 'Erro',
            technical: 'error',
            icon: Icons.error_outline_rounded,
            color: Colors.red,
          ),
      };
    }

    // GPS
    if (locationPermission != null) {
      return switch (locationPermission!) {
        LocationPermission.always => _BadgeInfo(
            label: 'Concedida (sempre)',
            technical: 'always',
            icon: Icons.check_circle_rounded,
            color: Colors.greenAccent,
          ),
        LocationPermission.whileInUse => _BadgeInfo(
            label: 'Concedida (em uso)',
            technical: 'whileInUse',
            icon: Icons.check_circle_outline_rounded,
            color: Colors.lightGreenAccent,
          ),
        LocationPermission.denied => _BadgeInfo(
            label: 'Negada (temporária)',
            technical: 'denied',
            icon: Icons.cancel_rounded,
            color: Colors.orangeAccent,
          ),
        LocationPermission.deniedForever => _BadgeInfo(
            label: 'Negada permanentemente',
            technical: 'deniedForever',
            icon: Icons.block_rounded,
            color: Colors.redAccent,
          ),
        LocationPermission.unableToDetermine => _BadgeInfo(
            label: 'Indeterminada',
            technical: 'unable',
            icon: Icons.help_outline_rounded,
            color: Colors.white38,
          ),
      };
    }

    return _BadgeInfo(
      label: 'Não solicitada',
      technical: 'idle',
      icon: Icons.lock_outline_rounded,
      color: Colors.white38,
    );
  }
}

class _BadgeInfo {
  const _BadgeInfo({
    required this.label,
    required this.technical,
    required this.icon,
    required this.color,
  });

  final String label;
  final String technical;
  final IconData icon;
  final Color color;
}
