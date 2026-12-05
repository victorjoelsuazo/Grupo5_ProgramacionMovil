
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
  SubastaService._() {
    _ofertas.addAll(_ofertasIniciales());
  }

  static final SubastaService _instancia = SubastaService._();

  factory SubastaService() => _instancia;

  final List<Subasta> _subastas = [
    ...DatosPrueba.subastas,
    ...DatosPrueba.historial,
  ];

  final List<Oferta> _ofertas = [];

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

  List<Oferta> _ofertasDe(String subastaId) {
    return _ofertas
        .where((o) => o.subastaId == subastaId)
        .toList();
  }

  bool _estaFinalizada(Subasta subasta) {
    return subasta.finalizada ||
        !subasta.fechaCierre.isAfter(DateTime.now());
  }

  List<Oferta> _ofertasIniciales() {
    const postores = [
      'María López',
      'Carlos Pérez',
      'Ana Torres',
      'Luis Mejía',
    ];

    final lista = <Oferta>[];

    for (final s in _subastas) {
      if (s.ofertas <= 0) continue;

      for (var i = 1; i <= s.ofertas; i++) {
        final indice = (s.ofertas - i) % postores.length;

        final avance =
            (s.ofertaActual - s.ofertaInicial) * i / s.ofertas;

        lista.add(
          Oferta(
            id: '${s.id}-$i',
            subastaId: s.id,
            usuarioId: 'ext-$indice',
            nombreUsuario: postores[indice],
            monto: (s.ofertaInicial + avance).roundToDouble(),
            fecha: DateTime.now().subtract(
              Duration(hours: s.ofertas - i + 1),
            ),
          ),
        );
      }
    }

    return lista;
  }

  // ---------------- CONSULTAS ----------------

  Future<List<Subasta>> obtenerSubastas() async {
    await _retardo();

    return _subastas
        .where((s) => !_estaFinalizada(s))
        .toList();
  }

  // Historial general de subastas finalizadas.
  Future<List<Subasta>> obtenerHistorial() async {
    await _retardo();

    return _subastas
        .where(_estaFinalizada)
        .toList();
  }

  // Historial personal:
  // únicamente subastas finalizadas donde el usuario ofertó.
  Future<List<Subasta>> obtenerHistorialUsuario(
    String usuarioId,
  ) async {
    await _retardo();

    final subastasParticipadas = _ofertas
        .where((oferta) => oferta.usuarioId == usuarioId)
        .map((oferta) => oferta.subastaId)
        .toSet();

    return _subastas.where((subasta) {
      return _estaFinalizada(subasta) &&
          subastasParticipadas.contains(subasta.id);
    }).toList();
  }

  Future<Subasta?> obtenerPorId(String id) async {
    await _retardo();
    return _buscar(id);
  }

  Future<List<Oferta>> obtenerOfertas(String subastaId) async {
    await _retardo();
    return _ofertasDe(subastaId);
  }

  // Ganador: oferta más alta de una subasta finalizada.
  Future<Oferta?> obtenerGanador(String subastaId) async {
    final subasta = _buscar(subastaId);

    if (subasta == null || !_estaFinalizada(subasta)) {
      return null;
    }

    Oferta? mejor;

    for (final oferta in _ofertasDe(subastaId)) {
      if (mejor == null || oferta.monto > mejor.monto) {
        mejor = oferta;
      }
    }

    return mejor;
  }

  // ---------------- PUBLICACIONES ----------------

  Future<void> publicarSubasta(Subasta subasta) async {
    await _retardo();

    _subastas.add(subasta);
    _cambios.add(subasta.id);
  }

  Future<void> actualizarSubasta(Subasta subasta) async {
    await _retardo();

    final i = _subastas.indexWhere((s) => s.id == subasta.id);

    if (i == -1) {
      throw Exception('La subasta ya no existe.');
    }

    _subastas[i] = subasta;
    _cambios.add(subasta.id);
  }

  Future<void> eliminarSubasta(String id) async {
    await _retardo();

    _subastas.removeWhere((s) => s.id == id);
    _ofertas.removeWhere((o) => o.subastaId == id);

    _cambios.add(id);
  }

  // ---------------- OFERTAS ----------------

  Future<Subasta> ofertar({
    required String subastaId,
    required String usuarioId,
    required String nombreUsuario,
    required double monto,
  }) async {
    await _retardo();

    final i = _subastas.indexWhere((s) => s.id == subastaId);

    if (i == -1) {
      throw OfertaInvalidaException(
        'La subasta ya no existe.',
      );
    }

    final subasta = _subastas[i];

    if (_estaFinalizada(subasta)) {
      throw OfertaInvalidaException(
        'Esta subasta ya finalizó y no acepta nuevas ofertas.',
      );
    }

    if (monto <= subasta.ofertaActual) {
      throw OfertaInvalidaException(
        'Tu oferta debe superar L ${subasta.ofertaActual.toStringAsFixed(0)}.',
      );
    }

    final nuevaOferta = Oferta(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      subastaId: subastaId,
      usuarioId: usuarioId,
      nombreUsuario: nombreUsuario,
      monto: monto,
      fecha: DateTime.now(),
    );

    _ofertas.add(nuevaOferta);

    final actualizada = subasta.copyWith(
      ofertaActual: monto,
      ofertas: subasta.ofertas + 1,
    );

    _subastas[i] = actualizada;

    _cambios.add(subastaId);

    return actualizada;
  }

  // ---------------- STREAMS ----------------

  Stream<Subasta?> subastaEnVivo(String id) async* {
    yield _buscar(id);

    await for (final cambio in _cambios.stream) {
      if (cambio == id) {
        yield _buscar(id);
      }
    }
  }

  Stream<List<Oferta>> ofertasEnVivo(String subastaId) async* {
    yield _ofertasDe(subastaId);

    await for (final cambio in _cambios.stream) {
      if (cambio == subastaId) {
        yield _ofertasDe(subastaId);
      }
    }
  }

  Stream<Duration> tiempoRestante(DateTime cierre) async* {
    while (true) {
      final resto = cierre.difference(DateTime.now());

      if (resto <= Duration.zero) {
        yield Duration.zero;
        return;
      }

      yield resto;

      await Future.delayed(
        const Duration(seconds: 1),
      );
    }
  }
}
