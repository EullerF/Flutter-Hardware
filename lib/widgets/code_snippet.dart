/// Widget para exibir trechos de código com destaque visual.
///
/// Usado durante a aula para mostrar exemplos de código Dart
/// diretamente na aplicação de demonstração.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CodeSnippet extends StatelessWidget {
  const CodeSnippet({
    super.key,
    required this.title,
    required this.code,
  });

  final String title;
  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0D1117),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header do snippet
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                const Icon(Icons.code_rounded,
                    color: Colors.white38, size: 16),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white38,
                    fontFamily: 'monospace',
                  ),
                ),
                const Spacer(),
                // Botão copiar
                IconButton(
                  icon: const Icon(Icons.copy_rounded,
                      color: Colors.white38, size: 16),
                  tooltip: 'Copiar código',
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: code));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Código copiado!'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(color: Colors.white12, height: 1),
          // Código
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(16),
            child: Text(
              code,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFE6EDF3),
                fontFamily: 'monospace',
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
