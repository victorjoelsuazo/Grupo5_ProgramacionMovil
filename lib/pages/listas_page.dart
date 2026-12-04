
import 'package:flutter/material.dart';

import '../models/subasta.dart';
import '../services/subasta_service.dart';
import '../widgets/subasta_card.dart';
import '../widgets/ganador_texto.dart';

class ListaSubastasPage extends StatefulWidget {
  final bool historial;
  final ValueChanged<Subasta> onAbrir;
  final Set<String> seguidas;
  final ValueChanged<Subasta> onToggleSeguir;
  final String usuarioId;
  final ValueChanged<Subasta>? onEditar;
  final int refreshToken;

  const ListaSubastasPage({
    super.key,
    required this.historial,
    required this.onAbrir,
    required this.seguidas,
    required this.onToggleSeguir,
    this.usuarioId = 'u_demo',
    this.onEditar,
    this.refreshToken = 0,
  });

  @override
  State<ListaSubastasPage> createState() =>
      _ListaSubastasPageState();
}

class _ListaSubastasPageState extends State<ListaSubastasPage> {
  late Future<List<Subasta>> _listaFuture;

  @override
  void initState() {
    super.initState();
    _listaFuture = _obtenerLista();
  }

  Future<List<Subasta>> _obtenerLista() {
    return widget.historial
        ? SubastaService().obtenerHistorial()
        : SubastaService().obtenerSubastas();
  }

  @override
  void didUpdateWidget(covariant ListaSubastasPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      _actualizarLista();
    }
  }

  void _actualizarLista() {
    setState(() {
      _listaFuture = _obtenerLista();
    });
  }

  Future<void> _eliminarSubasta(Subasta subasta) async {
    if (subasta.vendedorId != widget.usuarioId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No podés eliminar esta publicación.'),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: Text(
          '¿Estás seguro de que deseas eliminar "${subasta.titulo}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await SubastaService().eliminarSubasta(subasta.id);

      if (!mounted) return;

      _actualizarLista();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Publicación eliminada correctamente.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo eliminar la publicación: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _encabezado(String titulo, int cantidad) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '$cantidad',
            style: TextStyle(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _mensajeVacio(String mensaje, IconData icono) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(
            icono,
            size: 42,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 10),
          Text(
            mensaje,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

    Widget _construirGrid(
    List<Subasta> lista,
    double ancho, {
    bool sonPropias = false,
  }) {
    final count = ancho >= 950
        ? 4
        : ancho >= 650
            ? 3
            : ancho >= 390
                ? 2
                : 1;
    final anchoColumna = (ancho - 28 - 12 * (count - 1)) / count;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      itemCount: lista.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: count,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        // En "Mis publicaciones" se suma la fila de Editar y Eliminar.
        mainAxisExtent: SubastaCard.altoPara(context, anchoColumna) +
            (sonPropias ? 54 : 0),
      ),
      itemBuilder: (context, index) {
        final item = lista[index];

        return Column(
          children: [
            Expanded(
              child: SubastaCard(
                subasta: item,
                onTap: () => widget.onAbrir(item),
                mostrarTiempo: !widget.historial,
                siguiendo: widget.seguidas.contains(item.id),
                onToggleSeguir: () {
                  widget.onToggleSeguir(item);
                },
                pie: widget.historial
                    ? GanadorTexto(
                        key: ValueKey(item.id),
                        subastaId: item.id,
                      )
                    : null,
              ),
            ),
            if (sonPropias) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: widget.onEditar == null
                          ? null
                          : () => widget.onEditar!(item),
                      icon: const Icon(
                        Icons.edit_outlined,
                        size: 17,
                      ),
                      label: const Text('Editar'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 38),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Eliminar publicación',
                    onPressed: () => _eliminarSubasta(item),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Subasta>>(
      future: _listaFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 12),
                  const Text(
                    'No pudimos cargar las publicaciones.',
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _actualizarLista,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          );
        }

        final lista = snapshot.data ?? [];

        if (widget.historial) {
          if (lista.isEmpty) {
            return _mensajeVacio(
              'Aquí encontrarás tus experiencias solidarias.',
              Icons.history,
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _encabezado(
                      'Historial de subastas',
                      lista.length,
                    ),
                    _construirGrid(
                      lista,
                      constraints.maxWidth,
                    ),
                  ],
                ),
              );
            },
          );
        }

        final propias = lista
            .where(
              (s) => s.vendedorId == widget.usuarioId,
            )
            .toList();

        final seguidas = lista
            .where(
              (s) =>
                  widget.seguidas.contains(s.id) &&
                  s.vendedorId != widget.usuarioId,
            )
            .toList();

        return LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _encabezado(
                    'Mis publicaciones',
                    propias.length,
                  ),
                  if (propias.isEmpty)
                    _mensajeVacio(
                      'Todavía no has publicado ninguna subasta.',
                      Icons.add_box_outlined,
                    )
                  else
                    _construirGrid(
                      propias,
                      constraints.maxWidth,
                      sonPropias: true,
                    ),
                  const Divider(height: 32),
                  _encabezado(
                    'Subastas que sigues',
                    seguidas.length,
                  ),
                  if (seguidas.isEmpty)
                    _mensajeVacio(
                      'Todavía no sigues ninguna subasta.',
                      Icons.favorite_border,
                    )
                  else
                    _construirGrid(
                      seguidas,
                      constraints.maxWidth,
                    ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
