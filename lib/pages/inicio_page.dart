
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

  final TextEditingController _busquedaController =
      TextEditingController();

  String _busqueda = '';
  String _categoriaSeleccionada = 'Todas';
  String _orden = 'Mayor oferta';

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
    _cargarSubastas();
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

      final coincideCategoria =
          _categoriaSeleccionada == 'Todas' ||
          subasta.categoria == _categoriaSeleccionada;

      return coincideBusqueda && coincideCategoria;
    }).toList();

    if (_orden == 'Mayor oferta') {
      resultado.sort(
        (a, b) => b.ofertaActual.compareTo(a.ofertaActual),
      );
    } else if (_orden == 'Menor oferta') {
      resultado.sort(
        (a, b) => a.ofertaActual.compareTo(b.ofertaActual),
      );
    }

    return resultado;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _busquedaController,
              onChanged: (valor) {
                setState(() {
                  _busqueda = valor.trim().toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Buscar subastas...',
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
          ),

          SizedBox(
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
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subastas disponibles',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                DropdownButton<String>(
                  value: _orden,
                  underline: const SizedBox(),
                  items: const [
                    DropdownMenuItem(
                      value: 'Mayor oferta',
                      child: Text('Mayor oferta'),
                    ),
                    DropdownMenuItem(
                      value: 'Menor oferta',
                      child: Text('Menor oferta'),
                    ),
                  ],
                  onChanged: (valor) {
                    if (valor != null) {
                      setState(() => _orden = valor);
                    }
                  },
                ),
              ],
            ),
          ),

          Expanded(
            child: FutureBuilder<List<Subasta>>(
              future: _subastasFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 12),
                        Text('Cargando subastas...'),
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
                            'No pudimos cargar las subastas.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _cargarSubastas,
                            icon: const Icon(Icons.refresh),
                            label: const Text('Reintentar'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final subastas = snapshot.data ?? [];
                final filtradas = _filtrarSubastas(subastas);

                if (filtradas.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 52,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No encontramos subastas.',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Probá con otra búsqueda o categoría.',
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: () {
                              _busquedaController.clear();
                              setState(() {
                                _busqueda = '';
                                _categoriaSeleccionada = 'Todas';
                              });
                            },
                            child: const Text('Limpiar filtros'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                                return RefreshIndicator(
                  onRefresh: () async {
                    _cargarSubastas();
                    await _subastasFuture;
                  },
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final usable = constraints.maxWidth - 24;
                      final columnas = usable <= 0 ? 1 : (usable / 362).ceil();
                      final anchoColumna =
                          (usable - 12 * (columnas - 1)) / columnas;

                      return GridView.builder(
                        padding: const EdgeInsets.all(12),
                        physics: const AlwaysScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columnas,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          mainAxisExtent:
                              SubastaCard.altoPara(context, anchoColumna),
                        ),
                        itemCount: filtradas.length,
                        itemBuilder: (context, index) {
                          final subasta = filtradas[index];

                          return SubastaCard(
                            subasta: subasta,
                            onTap: () => widget.onAbrir(subasta),
                            siguiendo: widget.seguidas.contains(subasta.id),
                            onToggleSeguir: () =>
                                widget.onToggleSeguir(subasta),
                          );
                        },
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
