import 'package:flutter/material.dart';

import '../models/oferta.dart';
import '../services/subasta_service.dart';

class GanadorTexto extends StatefulWidget {
  final String subastaId;

  const GanadorTexto({super.key, required this.subastaId});

  @override
  State<GanadorTexto> createState() => _GanadorTextoState();
}

class _GanadorTextoState extends State<GanadorTexto> {
  late final Future<Oferta?> _ganador;

  @override
  void initState() {
    super.initState();
    _ganador = SubastaService().obtenerGanador(widget.subastaId);
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return FutureBuilder<Oferta?>(
      future: _ganador,
      builder: (context, snapshot) {
        final String texto;
        if (snapshot.connectionState != ConnectionState.done) {
          texto = 'Calculando ganador...';
        } else if (snapshot.hasError) {
          texto = 'No se pudo obtener el ganador';
        } else if (snapshot.data == null) {
          texto = 'Sin ofertas';
        } else {
          texto = 'Ganador: ${snapshot.data!.nombreUsuario}';
        }

        return Row(
          children: [
            Icon(Icons.emoji_events, size: 18, color: tema.colorScheme.primary),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                texto,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}