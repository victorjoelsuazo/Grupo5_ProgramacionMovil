
class Subasta {
  final String id;
  final String titulo;
  final String descripcion;
  final String imagen;
  final double ofertaActual;
  final double ofertaInicial;
  final int ofertas;
  final DateTime fechaCierre;
  final String vendedorId;
  final String categoria;

  const Subasta({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.imagen,
    required this.ofertaActual,
    required this.ofertaInicial,
    required this.ofertas,
    required this.fechaCierre,
    required this.vendedorId,
    required this.categoria,
  });

  bool get finalizada => DateTime.now().isAfter(fechaCierre);

  String get tiempoRestante {
    final resto = fechaCierre.difference(DateTime.now());

    if (resto.isNegative) return 'Finalizada';

    if (resto.inDays >= 1) {
      return '${resto.inDays} día${resto.inDays == 1 ? '' : 's'}';
    }

    final h = resto.inHours.toString().padLeft(2, '0');
    final m = (resto.inMinutes % 60).toString().padLeft(2, '0');

    return '$h h $m min';
  }

  Subasta copyWith({
    String? titulo,
    String? descripcion,
    String? imagen,
    double? ofertaActual,
    double? ofertaInicial,
    int? ofertas,
    DateTime? fechaCierre,
    String? vendedorId,
    String? categoria,
  }) {
    return Subasta(
      id: id,
      titulo: titulo ?? this.titulo,
      descripcion: descripcion ?? this.descripcion,
      imagen: imagen ?? this.imagen,
      ofertaActual: ofertaActual ?? this.ofertaActual,
      ofertaInicial: ofertaInicial ?? this.ofertaInicial,
      ofertas: ofertas ?? this.ofertas,
      fechaCierre: fechaCierre ?? this.fechaCierre,
      vendedorId: vendedorId ?? this.vendedorId,
      categoria: categoria ?? this.categoria,
    );
  }
}
