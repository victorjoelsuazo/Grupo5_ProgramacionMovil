import 'dart:async';

import '../models/oferta.dart';
import '../models/subasta.dart';
import 'datos_prueba.dart';

class OfertaInvalidaException implements Exception {
  final String mensaje;
  OfertaInvalidaException(this.mensaje);

  @override
  String toString() => mensaje;
}

class SubastaService {
  static final SubastaService _instancia = SubastaService._();
  factory SubastaService() => _instancia;

  SubastaService._() {
    _ofertas.addAll(_ofertasIniciales());
  }

  final List<Subasta> _subastas = [
    ...DatosPrueba.subastas,
    ...DatosPrueba.historial,
  ];
  final List<Oferta> _ofertas = [];

  // Avisa el id de la subasta que cambió (nueva oferta, edición o borrado).
  final StreamController<String> _cambios =
      StreamController<String>.broadcast();

  Future<void> _retardo() =>
      Future.delayed(const Duration(milliseconds: 600));

  Subasta? _buscar(String id) {
    for (final s in _subastas) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<Oferta> _ofertasDe(String subastaId) =>
      _ofertas.where((o) => o.subastaId == subastaId).toList();

  // Genera tantas ofertas como indique cada subasta de prueba, subiendo
  // desde la oferta inicial hasta la actual, para que los datos sean coherentes.
  List<Oferta> _ofertasIniciales() {
    const postores = ['María López', 'Carlos Pérez', 'Ana Torres', 'Luis Mejía'];
    final lista = <Oferta>[];
    for (final s in _subastas) {
      for (var i = 1; i <= s.ofertas; i++) {
        final indice = (s.ofertas - i) % postores.length;
        final avance = (s.ofertaActual - s.ofertaInicial) * i / s.ofertas;
        lista.add(Oferta(
          id: '${s.id}-$i',
          subastaId: s.id,
          usuarioId: 'ext-$indice',
          nombreUsuario: postores[indice],
          monto: (s.ofertaInicial + avance).roundToDouble(),
          fecha: DateTime.now().subtract(Duration(hours: s.ofertas - i + 1)),
        ));
      }
    }
    return lista;
  }

  // ---------- Consultas (Future) ----------

  Future<List<Subasta>> obtenerSubastas() async {
    await _retardo();
    return _subastas.where((s) => !s.finalizada).toList();
  }

  Future<List<Subasta>> obtenerHistorial() async {
    await _retardo();
    return _subastas.where((s) => s.finalizada).toList();
  }

  Future<Subasta?> obtenerPorId(String id) async {
    await _retardo();
    return _buscar(id);
  }

  Future<List<Oferta>> obtenerOfertas(String subastaId) async {
    await _retardo();
    return _ofertasDe(subastaId);
  }

  // Ganador = la oferta más alta de una subasta que ya cerró.
  Future<Oferta?> obtenerGanador(String subastaId) async {
    final subasta = _buscar(subastaId);
    if (subasta == null || !subasta.finalizada) return null;

    Oferta? mejor;
    for (final o in _ofertasDe(subastaId)) {
      if (mejor == null || o.monto > mejor.monto) mejor = o;
    }
    return mejor;
  }

  // ---------- Escritura (Future) ----------

  Future<void> publicarSubasta(Subasta subasta) async {
    await _retardo();
    _subastas.add(subasta);
  }

  Future<void> actualizarSubasta(Subasta subasta) async {
    await _retardo();
    final i = _subastas.indexWhere((s) => s.id == subasta.id);
    if (i == -1) throw Exception('La subasta ya no existe.');
    _subastas[i] = subasta;
    _cambios.add(subasta.id);
  }

  Future<void> eliminarSubasta(String id) async {
    await _retardo();
    _subastas.removeWhere((s) => s.id == id);
    _ofertas.removeWhere((o) => o.subastaId == id);
    _cambios.add(id);
  }

  Future<Subasta> ofertar({
    required String subastaId,
    required String usuarioId,
    required String nombreUsuario,
    required double monto,
  }) async {
    await _retardo();
    final i = _subastas.indexWhere((s) => s.id == subastaId);
    if (i == -1) throw OfertaInvalidaException('La subasta ya no existe.');

    final subasta = _subastas[i];
    if (subasta.finalizada) {
      throw OfertaInvalidaException('Esta subasta ya finalizó.');
    }
    if (monto <= subasta.ofertaActual) {
      throw OfertaInvalidaException(
        'Tu oferta debe superar L ${subasta.ofertaActual.toStringAsFixed(0)}.',
      );
    }

    _ofertas.add(Oferta(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subastaId: subastaId,
      usuarioId: usuarioId,
      nombreUsuario: nombreUsuario,
      monto: monto,
      fecha: DateTime.now(),
    ));
    final actualizada = subasta.copyWith(
      ofertaActual: monto,
      ofertas: subasta.ofertas + 1,
    );
    _subastas[i] = actualizada;
    _cambios.add(subastaId);
    return actualizada;
  }

  // ---------- Streams ----------

  // Emite la subasta ahora y cada vez que cambia (null si la eliminan).
  Stream<Subasta?> subastaEnVivo(String id) async* {
    yield _buscar(id);
    await for (final cambio in _cambios.stream) {
      if (cambio == id) yield _buscar(id);
    }
  }

  // Emite la lista de ofertas ahora y cada vez que llega una nueva.
  Stream<List<Oferta>> ofertasEnVivo(String subastaId) async* {
    yield _ofertasDe(subastaId);
    await for (final cambio in _cambios.stream) {
      if (cambio == subastaId) yield _ofertasDe(subastaId);
    }
  }

  // Emite el tiempo restante cada segundo y termina al llegar a cero.
  Stream<Duration> tiempoRestante(DateTime cierre) async* {
    while (true) {
      final resto = cierre.difference(DateTime.now());
      if (resto.isNegative) {
        yield Duration.zero;
        return;
      }
      yield resto;
      await Future.delayed(const Duration(seconds: 1));
    }
  }
}