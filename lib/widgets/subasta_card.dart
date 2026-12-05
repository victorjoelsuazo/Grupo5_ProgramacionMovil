
import 'package:flutter/material.dart';
import '../models/subasta.dart';

class SubastaCard extends StatelessWidget {
  final Subasta subasta;
  final VoidCallback onTap;
  final bool mostrarTiempo;
  final bool siguiendo;
  final VoidCallback onToggleSeguir;
  final Widget? pie;

  const SubastaCard({
    super.key,
    required this.subasta,
    required this.onTap,
    this.mostrarTiempo = true,
    this.siguiendo = false,
    required this.onToggleSeguir,
    this.pie,
  });

  @override
  Widget build(BuildContext context) {
    final bool finalizada = subasta.finalizada;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Imagen
            Stack(
              children: [
                AspectRatio(
                  aspectRatio: 1.55,
                  child: Image.asset(
                    subasta.imagen,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          size: 42,
                          color: Colors.grey.shade500,
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Material(
                    color: Colors.white.withValues(alpha: 0.95),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: siguiendo
                          ? 'Dejar de seguir'
                          : 'Seguir de cerca',
                      onPressed: onToggleSeguir,
                      icon: Icon(
                        siguiendo
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: siguiendo ? Colors.red : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),
                if (finalizada)
                  Positioned(
                    left: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Finalizada',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // Información
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subasta.categoria,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),

                  Text(
                    subasta.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Text(
                    'Aporte actual',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),

                  Text(
                    'L ${subasta.ofertaActual}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 17,
                        color: Colors.grey.shade600,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          '${subasta.ofertas} participantes',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),

                  if (mostrarTiempo) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 17,
                          color: finalizada
                              ? Colors.grey
                              : Colors.orange.shade700,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            subasta.tiempoRestante,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: finalizada
                                  ? Colors.grey
                                  : Colors.orange.shade800,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],

                  if (pie != null) ...[
                    const SizedBox(height: 12),
                    pie!,
                  ] else ...[
                    const SizedBox(height: 14),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final botonesVerticales =
                            constraints.maxWidth < 300;

                        final botonSeguir = OutlinedButton.icon(
                          onPressed: onToggleSeguir,
                          icon: Icon(
                            siguiendo
                                ? Icons.favorite
                                : Icons.favorite_border,
                            size: 17,
                          ),
                          label: Text(
                            siguiendo ? 'Siguiendo' : 'Seguir',
                          ),
                        );

                        final botonApoyar = FilledButton(
                          onPressed: finalizada ? null : onTap,
                          child: const Text('Quiero apoyar ❤️'),
                        );

                        if (botonesVerticales) {
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              botonSeguir,
                              const SizedBox(height: 8),
                              botonApoyar,
                            ],
                          );
                        }

                        return Row(
                          children: [
                            Expanded(child: botonSeguir),
                            const SizedBox(width: 8),
                            Expanded(child: botonApoyar),
                          ],
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
