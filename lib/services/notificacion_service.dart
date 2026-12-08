import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../models/subasta.dart';
import 'subasta_service.dart';

class NotificacionService {
  static final NotificacionService _instancia = NotificacionService._();

  factory NotificacionService() => _instancia;

  NotificacionService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _listo = false;
  StreamSubscription<List<Subasta>>? _suscripcion;
  final Map<String, String?> _lideres = {};

  // Solo se usa en Android; en web o escritorio no hace nada.
  bool get _soportado =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _inicializar() async {
    if (_listo) return;

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _listo = true;
  }

  // Empieza a vigilar las subastas donde el usuario ya ofertó.
  Future<void> iniciar(String usuarioId) async {
    if (!_soportado) return;

    try {
      await _inicializar();
    } catch (e) {
      debugPrint('No se pudieron activar las notificaciones: $e');
      return;
    }

    await detener();
    _lideres.clear();

    _suscripcion = SubastaService()
        .misParticipacionesEnVivo(usuarioId)
        .listen(
      (subastas) {
        for (final s in subastas) {
          final anterior = _lideres[s.id];
          final nuevoLider = s.ultimoOfertanteId;

          final superada = anterior == usuarioId &&
              nuevoLider != null &&
              nuevoLider != usuarioId;

          _lideres[s.id] = nuevoLider;
          if (superada) _mostrar(s);
        }
      },
      onError: (e) => debugPrint('Error vigilando ofertas: $e'),
    );
  }

  Future<void> detener() async {
    await _suscripcion?.cancel();
    _suscripcion = null;
  }

  Future<void> _mostrar(Subasta s) {
    return _plugin.show(
      id: s.id.hashCode & 0x7fffffff,
      title: 'Te superaron la oferta',
      body:
          'Hay una oferta más alta en "${s.titulo}": L ${s.ofertaActual.toStringAsFixed(0)}.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'ofertas_superadas',
          'Ofertas superadas',
          channelDescription: 'Avisa cuando alguien supera tu oferta',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}