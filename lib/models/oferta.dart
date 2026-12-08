import 'package:cloud_firestore/cloud_firestore.dart';

class Oferta {
  final String id;
  final String subastaId;
  final String usuarioId;
  final String nombreUsuario;
  final double monto;
  final DateTime fecha;

  const Oferta({
    required this.id,
    required this.subastaId,
    required this.usuarioId,
    required this.nombreUsuario,
    required this.monto,
    required this.fecha,
  });

  Map<String, dynamic> toMap() {
    return {
      'usuarioId': usuarioId,
      'nombreUsuario': nombreUsuario,
      'monto': monto,
      'fecha': Timestamp.fromDate(fecha),
    };
  }

  factory Oferta.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
    String subastaId,
  ) {
    final d = doc.data()!;
    return Oferta(
      id: doc.id,
      subastaId: subastaId,
      usuarioId: d['usuarioId'] as String? ?? '',
      nombreUsuario: d['nombreUsuario'] as String? ?? '',
      monto: (d['monto'] as num).toDouble(),
      fecha: (d['fecha'] as Timestamp).toDate(),
    );
  }
}