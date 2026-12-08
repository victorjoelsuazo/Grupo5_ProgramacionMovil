import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/oferta.dart';
import '../models/subasta.dart';
import 'datos_prueba.dart';

class OfertaInvalidaException implements Exception {
  final String mensaje;

  OfertaInvalidaException(this.mensaje);

  @override
  String toString() => mensaje;
}

// Resultado interno de la transacción de ofertar.
class _ResultadoOferta {
  final Subasta? subasta;
  final String? error;

  _ResultadoOferta({this.subasta, this.error});
}

class SubastaService {
  static final SubastaService _instancia = SubastaService._();

  factory SubastaService() => _instancia;

  SubastaService._();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _datosVerificados = false;

  CollectionReference<Map<String, dynamic>> get _subastas =>
      _db.collection('subastas');

  CollectionReference<Map<String, dynamic>> _ofertasDe(String subastaId) =>
      _subastas.doc(subastaId).collection('ofertas');

  // ---------------- DATOS DE PRUEBA ----------------

  // Sube los datos de prueba la primera vez que la base está vacía.
  Future<void> _asegurarDatos() async {
    if (_datosVerificados) return;
    final existentes = await _subastas.limit(1).get();
    if (existentes.docs.isEmpty) await sembrarDatosDemo();
    _datosVerificados = true;
  }

  Future<void> sembrarDatosDemo() async {
    final lote = _db.batch();

    for (final s in [...DatosPrueba.subastas, ...DatosPrueba.historial]) {
      final ofertas = _ofertasIniciales(s);

      lote.set(_subastas.doc(s.id), {
        ...s.toMap(),
        'participantes': ofertas.map((o) => o.usuarioId).toSet().toList(),
      });

      for (final o in ofertas) {
        lote.set(_ofertasDe(s.id).doc(o.id), o.toMap());
      }
    }

    await lote.commit();
  }

  // Genera tantas ofertas como indique la subasta, subiendo desde la oferta
  // inicial hasta la actual, para que los datos sean coherentes.
  List<Oferta> _ofertasIniciales(Subasta s) {
    const postores = [
      'María López',
      'Carlos Pérez',
      'Ana Torres',
      'Luis Mejía',
    ];

    final lista = <Oferta>[];
    for (var i = 1; i <= s.ofertas; i++) {
      final indice = (s.ofertas - i) % postores.length;
      final avance = (s.ofertaActual - s.ofertaInicial) * i / s.ofertas;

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
    return lista;
  }

  // ---------------- CONSULTAS ----------------

  Future<List<Subasta>> obtenerSubastas() async {
    await _asegurarDatos();

    final snap = await _subastas
        .where('fechaCierre', isGreaterThan: Timestamp.now())
        .orderBy('fechaCierre')
        .get();

    return snap.docs.map(Subasta.fromFirestore).toList();
  }

  Future<List<Subasta>> obtenerHistorial() async {
    await _asegurarDatos();

    final snap = await _subastas
        .where('fechaCierre', isLessThanOrEqualTo: Timestamp.now())
        .orderBy('fechaCierre', descending: true)
        .get();

    return snap.docs.map(Subasta.fromFirestore).toList();
  }

  // Subastas ya cerradas en las que el usuario hizo al menos una oferta.
  Future<List<Subasta>> obtenerHistorialUsuario(String usuarioId) async {
    final snap = await _subastas
        .where('participantes', arrayContains: usuarioId)
        .get();

    return snap.docs
        .map(Subasta.fromFirestore)
        .where((s) => s.finalizada)
        .toList();
  }

  Future<Subasta?> obtenerPorId(String id) async {
    final doc = await _subastas.doc(id).get();
    return doc.exists ? Subasta.fromFirestore(doc) : null;
  }

  Future<List<Oferta>> obtenerOfertas(String subastaId) async {
    final snap = await _ofertasDe(subastaId).orderBy('fecha').get();

    return snap.docs
        .map((d) => Oferta.fromFirestore(d, subastaId))
        .toList();
  }

  // Ganador = la oferta más alta de una subasta que ya cerró.
  Future<Oferta?> obtenerGanador(String subastaId) async {
    final subasta = await obtenerPorId(subastaId);
    if (subasta == null || !subasta.finalizada) return null;

    final snap = await _ofertasDe(subastaId)
        .orderBy('monto', descending: true)
        .limit(1)
        .get();

    if (snap.docs.isEmpty) return null;
    return Oferta.fromFirestore(snap.docs.first, subastaId);
  }

  // ---------------- ESCRITURA ----------------

  Future<void> publicarSubasta(Subasta subasta) async {
    await _subastas.doc(subasta.id).set({
      ...subasta.toMap(),
      'participantes': <String>[],
    });
  }

  Future<void> actualizarSubasta(Subasta subasta) async {
    try {
      await _subastas.doc(subasta.id).update({
        'titulo': subasta.titulo,
        'descripcion': subasta.descripcion,
        'imagen': subasta.imagen,
        'categoria': subasta.categoria,
        'ofertaInicial': subasta.ofertaInicial,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'not-found') {
        throw Exception('La subasta ya no existe.');
      }
      rethrow;
    }
  }

  Future<void> eliminarSubasta(String id) async {
    // Firestore no borra las subcolecciones solo: se borran las ofertas primero.
    final ofertas = await _ofertasDe(id).get();
    final lote = _db.batch();

    for (final o in ofertas.docs) {
      lote.delete(o.reference);
    }
    lote.delete(_subastas.doc(id));

    await lote.commit();
  }

  Future<Subasta> ofertar({
    required String subastaId,
    required String usuarioId,
    required String nombreUsuario,
    required double monto,
  }) async {
    final ref = _subastas.doc(subastaId);
    final nuevaOferta = _ofertasDe(subastaId).doc();

    final resultado = await _db.runTransaction<_ResultadoOferta>((tx) async {
      final doc = await tx.get(ref);

      if (!doc.exists) {
        return _ResultadoOferta(error: 'La subasta ya no existe.');
      }

      final subasta = Subasta.fromFirestore(doc);

      if (subasta.finalizada) {
        return _ResultadoOferta(error: 'Esta subasta ya finalizó.');
      }
      if (monto <= subasta.ofertaActual) {
        return _ResultadoOferta(
          error:
              'Tu oferta debe superar L ${subasta.ofertaActual.toStringAsFixed(0)}.',
        );
      }

      tx.update(ref, {
        'ofertaActual': monto,
        'ofertas': FieldValue.increment(1),
        'ultimoOfertanteId': usuarioId,
        'participantes': FieldValue.arrayUnion([usuarioId]),
      });

      tx.set(
        nuevaOferta,
        Oferta(
          id: nuevaOferta.id,
          subastaId: subastaId,
          usuarioId: usuarioId,
          nombreUsuario: nombreUsuario,
          monto: monto,
          fecha: DateTime.now(),
        ).toMap(),
      );

      return _ResultadoOferta(
        subasta: subasta.copyWith(
          ofertaActual: monto,
          ofertas: subasta.ofertas + 1,
          ultimoOfertanteId: usuarioId,
        ),
      );
    });

    if (resultado.error != null) {
      throw OfertaInvalidaException(resultado.error!);
    }
    return resultado.subasta!;
  }

  // ---------------- STREAMS ----------------

  // Emite la subasta ahora y cada vez que cambia (null si la eliminan).
  Stream<Subasta?> subastaEnVivo(String id) {
    return _subastas.doc(id).snapshots().map(
          (doc) => doc.exists ? Subasta.fromFirestore(doc) : null,
        );
  }

  // Emite la lista de ofertas ahora y cada vez que llega una nueva.
  Stream<List<Oferta>> ofertasEnVivo(String subastaId) {
    return _ofertasDe(subastaId).orderBy('fecha').snapshots().map(
          (snap) => snap.docs
              .map((d) => Oferta.fromFirestore(d, subastaId))
              .toList(),
        );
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