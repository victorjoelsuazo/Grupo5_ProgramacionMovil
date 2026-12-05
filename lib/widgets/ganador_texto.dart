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
          texto = 'Estamos preparando el resultado...';
        } else if (snapshot.hasError) {
          texto = 'No pudimos obtener el resultado.';
        } else if (snapshot.data == null) {
          texto = 'Esta donación cerró sin participantes.';
        } else {
          texto = '¡Gracias por apoyar, ${snapshot.data!.nombreUsuario}!';
        }

        return Row(
          children: [
            Icon(
              Icons.favorite,
              size: 18,
              color: tema.colorScheme.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                texto,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: tema.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
