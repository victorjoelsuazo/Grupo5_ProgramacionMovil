import 'package:cloud_firestore/cloud_firestore.dart';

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
  final String? ultimoOfertanteId;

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
    this.ultimoOfertanteId,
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

  Map<String, dynamic> toMap() {
    return {
      'titulo': titulo,
      'descripcion': descripcion,
      'imagen': imagen,
      'ofertaActual': ofertaActual,
      'ofertaInicial': ofertaInicial,
      'ofertas': ofertas,
      'fechaCierre': Timestamp.fromDate(fechaCierre),
      'vendedorId': vendedorId,
      'categoria': categoria,
      'ultimoOfertanteId': ultimoOfertanteId,
    };
  }

  factory Subasta.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data()!;
    return Subasta(
      id: doc.id,
      titulo: d['titulo'] as String? ?? '',
      descripcion: d['descripcion'] as String? ?? '',
      imagen: d['imagen'] as String? ?? '',
      ofertaActual: (d['ofertaActual'] as num).toDouble(),
      ofertaInicial: (d['ofertaInicial'] as num).toDouble(),
      ofertas: (d['ofertas'] as num?)?.toInt() ?? 0,
      fechaCierre: (d['fechaCierre'] as Timestamp).toDate(),
      vendedorId: d['vendedorId'] as String? ?? '',
      categoria: d['categoria'] as String? ?? '',
      ultimoOfertanteId: d['ultimoOfertanteId'] as String?,
    );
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
    String? ultimoOfertanteId,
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
      ultimoOfertanteId: ultimoOfertanteId ?? this.ultimoOfertanteId,
    );
  }
}