import 'package:flutter/material.dart';

import '../models/subasta.dart';
import '../services/subasta_service.dart';
import '../widgets/subasta_card.dart';

class InicioPage extends StatefulWidget {
  final ValueChanged<Subasta> onAbrir;
  final Set<String> seguidas;
  final ValueChanged<Subasta> onToggleSeguir;
  final int refreshToken;

  const InicioPage({
    super.key,
    required this.onAbrir,
    required this.seguidas,
    required this.onToggleSeguir,
    this.refreshToken = 0,
  });

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  late Future<List<Subasta>> _subastasFuture;

  final TextEditingController _busquedaController = TextEditingController();

  String _busqueda = '';
  String _categoriaSeleccionada = 'Todas';
  String _orden = 'Mayor monto actual';

  final List<String> _categorias = [
    'Todas',
    'Tecnología',
    'Deportes',
    'Accesorios',
    'Libros',
    'Música',
    'Hogar',
  ];

  @override
  void initState() {
    super.initState();
    _subastasFuture = SubastaService().obtenerSubastas();
  }

  @override
  void didUpdateWidget(covariant InicioPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.refreshToken != widget.refreshToken) {
      _cargarSubastas();
    }
  }

  void _cargarSubastas() {
    setState(() {
      _subastasFuture = SubastaService().obtenerSubastas();
    });
  }

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  List<Subasta> _filtrarSubastas(List<Subasta> subastas) {
    final resultado = subastas.where((subasta) {
      final coincideBusqueda =
          subasta.titulo.toLowerCase().contains(_busqueda) ||
              subasta.categoria.toLowerCase().contains(_busqueda);

      final coincideCategoria = _categoriaSeleccionada == 'Todas' ||
          subasta.categoria == _categoriaSeleccionada;

      return coincideBusqueda && coincideCategoria;
    }).toList();

    if (_orden == 'Mayor monto actual') {
      resultado.sort(
        (a, b) => b.ofertaActual.compareTo(a.ofertaActual),
      );
    } else {
      resultado.sort(
        (a, b) => a.ofertaActual.compareTo(b.ofertaActual),
      );
    }

    return resultado;
  }

  Widget _construirEncabezado() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _busquedaController,
        onChanged: (valor) {
          setState(() {
            _busqueda = valor.trim().toLowerCase();
          });
        },
        decoration: InputDecoration(
          hintText: 'Buscá artículos o categorías...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _busqueda.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    _busquedaController.clear();
                    setState(() => _busqueda = '');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _construirCategorias() {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        scrollDirection: Axis.horizontal,
        itemCount: _categorias.length,
        itemBuilder: (context, index) {
          final categoria = _categorias[index];

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(categoria),
              selected: _categoriaSeleccionada == categoria,
              onSelected: (_) {
                setState(() {
                  _categoriaSeleccionada = categoria;
                });
              },
            ),
          );
        },
      ),
    );
  }

  Widget _construirTituloSeccion() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compacto = constraints.maxWidth < 380;

          return Row(
            children: [
              Expanded(
                child: Text(
                  'Donaciones disponibles',
                  style: TextStyle(
                    fontSize: compacto ? 16 : 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              DropdownButton<String>(
                value: _orden,
                underline: const SizedBox(),
                isDense: true,
                items: const [
                  DropdownMenuItem(
                    value: 'Mayor monto actual',
                    child: Text('Mayor monto'),
                  ),
                  DropdownMenuItem(
                    value: 'Menor monto actual',
                    child: Text('Menor monto'),
                  ),
                ],
                onChanged: (valor) {
                  if (valor != null) {
                    setState(() => _orden = valor);
                  }
                },
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mensajeVacio({required bool catalogoVacio}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              catalogoVacio ? Icons.inventory_2_outlined : Icons.search_off,
              size: 52,
              color: Colors.grey,
            ),
            const SizedBox(height: 12),
            Text(
              catalogoVacio
                  ? 'Todavía no hay donaciones disponibles.'
                  : 'No encontramos artículos.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              catalogoVacio
                  ? 'Cuando se publiquen nuevos artículos, aparecerán aquí.'
                  : 'Probá con otra búsqueda o seleccioná una categoría diferente.',
              textAlign: TextAlign.center,
            ),
            TextButton(
              onPressed: catalogoVacio
                  ? _cargarSubastas
                  : () {
                      _busquedaController.clear();
                      setState(() {
                        _busqueda = '';
                        _categoriaSeleccionada = 'Todas';
                      });
                    },
              child: Text(
                catalogoVacio ? 'Volver a cargar' : 'Ver todas las donaciones',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetas(
    List<Subasta> subastas,
    double ancho,
  ) {
    const separacion = 16.0;
    const anchoMaximoTarjeta = 360.0;
    const anchoMinimoTarjeta = 270.0;

    final columnas =
        (ancho / (anchoMinimoTarjeta + separacion)).floor().clamp(1, 5);

    final anchoTarjeta = ((ancho - (separacion * (columnas - 1))) / columnas)
        .clamp(0.0, anchoMaximoTarjeta);

    return Wrap(
      spacing: separacion,
      runSpacing: separacion,
      alignment: WrapAlignment.start,
      children: [
        for (final subasta in subastas)
          SizedBox(
            width: anchoTarjeta,
            child: SubastaCard(
              subasta: subasta,
              onTap: () => widget.onAbrir(subasta),
              siguiendo: widget.seguidas.contains(subasta.id),
              onToggleSeguir: () {
                widget.onToggleSeguir(subasta);
              },
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          _construirEncabezado(),
          _construirCategorias(),
          _construirTituloSeccion(),
          Expanded(
            child: FutureBuilder<List<Subasta>>(
              future: _subastasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text(
                          'Estamos preparando todo para vos...',
                        ),
                      ],
                    ),
                  );
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 48,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No pudimos cargar las publicaciones. '
                            'Intentá nuevamente.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _cargarSubastas,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Volver a intentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final subastas = snapshot.data ?? [];
                final filtradas = _filtrarSubastas(subastas);

                if (filtradas.isEmpty) {
                  return _mensajeVacio(
                    catalogoVacio: subastas.isEmpty,
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async {
                    final nuevaCarga = SubastaService().obtenerSubastas();

                    setState(() {
                      _subastasFuture = nuevaCarga;
                    });

                    await nuevaCarga;
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final anchoContenido = constraints.maxWidth - 24;

                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.all(12),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              maxWidth: 1600,
                            ),
                            child: _construirTarjetas(
                              filtradas,
                              anchoContenido.clamp(0.0, 1600.0),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
