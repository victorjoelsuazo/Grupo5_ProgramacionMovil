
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
    if (widget.historial) {
      return SubastaService().obtenerHistorialUsuario(
        widget.usuarioId,
      );
    }

    return SubastaService().obtenerSubastas();
  }

  @override
  void didUpdateWidget(covariant ListaSubastasPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken ||
        oldWidget.usuarioId != widget.usuarioId) {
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
          content: Text(
            'Esta donación no se puede retirar desde tu cuenta.',
          ),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retirar mi donación'),
        content: Text(
          '¿Querés retirar "${subasta.titulo}"? '
          'Esta acción no se puede deshacer.',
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
            child: const Text('Sí, retirar'),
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
          content: Text('Tu donación fue retirada.'),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'No pudimos retirar tu donación. Intentá nuevamente.',
          ),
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
        mainAxisSize: MainAxisSize.min,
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

  // Tarjetas con altura natural: sin mainAxisExtent ni Expanded.
  Widget _construirGrid(
    List<Subasta> lista,
    double ancho, {
    bool sonPropias = false,
  }) {
    const separacion = 12.0;
    const anchoObjetivo = 300.0;
    const anchoMaximo = 360.0;

    final columnas = (ancho / (anchoObjetivo + separacion))
        .floor()
        .clamp(1, 4);

    final anchoTarjeta = ((ancho -
                separacion * (columnas - 1)) /
            columnas)
        .clamp(0.0, anchoMaximo);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 4,
      ),
      child: Wrap(
        spacing: separacion,
        runSpacing: separacion,
        alignment: WrapAlignment.start,
        children: [
          for (final item in lista)
            SizedBox(
              width: anchoTarjeta,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SubastaCard(
                    subasta: item,
                    onTap: () => widget.onAbrir(item),
                    mostrarTiempo: !widget.historial,
                    siguiendo: widget.seguidas.contains(item.id),
                    onToggleSeguir: () {
                      final finalizada = item.finalizada ||
                          !item.fechaCierre.isAfter(DateTime.now());

                      if (!finalizada) {
                        widget.onToggleSeguir(item);
                      }
                    },
                    pie: widget.historial
                        ? GanadorTexto(
                            key: ValueKey(item.id),
                            subastaId: item.id,
                          )
                        : null,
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
                              minimumSize: const Size(0, 40),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        IconButton(
                          tooltip: 'Retirar publicación',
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
              ),
            ),
        ],
      ),
    );
  }

  Widget _construirHistorial(List<Subasta> lista) {
    if (lista.isEmpty) {
      return Center(
        child: _mensajeVacio(
          'Todavía no participaste en ninguna subasta finalizada. '
          'Cuando realicés una oferta, encontrarás aquí tu historial.',
          Icons.history,
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _encabezado(
                'Mi historial de subastas',
                lista.length,
              ),
              _construirGrid(lista, constraints.maxWidth),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _contadorPestana(String titulo, int cantidad) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: Text(
            titulo,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 7,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$cantidad',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _contenidoPestana(
    List<Subasta> lista,
    String mensaje,
    IconData icono, {
    bool propias = false,
  }) {
    if (lista.isEmpty) {
      return Center(
        child: _mensajeVacio(mensaje, icono),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _encabezado(
                propias ? 'Mis publicaciones' : 'Donaciones que sigo',
                lista.length,
              ),
              _construirGrid(
                lista,
                constraints.maxWidth,
                sonPropias: propias,
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget _construirMiEspacio(List<Subasta> lista) {
    final propias = lista
        .where((s) => s.vendedorId == widget.usuarioId)
        .toList();

    final seguidas = lista
        .where(
          (s) =>
              widget.seguidas.contains(s.id) &&
              s.vendedorId != widget.usuarioId,
        )
        .toList();

    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: TabBar(
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(12),
                ),
                labelColor: Colors.white,
                unselectedLabelColor:
                    Theme.of(context).colorScheme.onSurface,
                tabs: [
                  Tab(
                    child: _contadorPestana(
                      'Mis publicaciones',
                      propias.length,
                    ),
                  ),
                  Tab(
                    child: _contadorPestana(
                      'Estoy siguiendo',
                      seguidas.length,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _contenidoPestana(
                  propias,
                  'Todavía no publicaste ninguna donación.',
                  Icons.add_box_outlined,
                  propias: true,
                ),
                _contenidoPestana(
                  seguidas,
                  'Todavía no seguís ninguna donación.',
                  Icons.favorite_border,
                ),
              ],
            ),
          ),
        ],
      ),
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
          return _construirHistorial(lista);
        }

        return _construirMiEspacio(lista);
      },
    );
  }
}
