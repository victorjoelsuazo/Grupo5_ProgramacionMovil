
import 'package:flutter/material.dart';

import '../models/oferta.dart';
import '../services/subasta_service.dart';

class GanadorTexto extends StatelessWidget {
  final String subastaId;

  const GanadorTexto({
    super.key,
    required this.subastaId,
  });

  String _protegerNombre(String nombre) {
    return nombre.trim().split(RegExp(r'\s+')).map((parte) {
      final caracteres = parte.runes.toList();

      if (caracteres.isEmpty) return '';

      final visibles = caracteres.take(2).toList();
      final asteriscos = '*' *
          (caracteres.length <= 2 ? 1 : caracteres.length - 2);

      return '${String.fromCharCodes(visibles)}$asteriscos';
    }).join(' ');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Oferta?>(
      future: SubastaService().obtenerGanador(subastaId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(8),
            child: LinearProgressIndicator(),
          );
        }

        if (snapshot.hasError || snapshot.data == null) {
          return const Text(
            'Subasta finalizada',
            style: TextStyle(fontWeight: FontWeight.w600),
          );
        }

        final ganador = snapshot.data!;
        final nombre = _protegerNombre(ganador.nombreUsuario);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Theme.of(context)
                .colorScheme
                .primaryContainer,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.emoji_events, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'Subasta finalizada',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Ganadora: $nombre',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'Oferta ganadora: L ${ganador.monto.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
