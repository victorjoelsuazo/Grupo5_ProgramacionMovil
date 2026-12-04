import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:grupo5_programovil/models/usuario.dart';
import 'package:grupo5_programovil/services/prefs_service.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('guarda y recupera la sesión', () async {
    final prefs = PrefsService();
    expect(await prefs.obtenerSesion(), isNull);

    await prefs.guardarSesion(
      const Usuario(id: 'u1', nombre: 'Prueba', correo: 'a@b.com'),
    );
    expect((await prefs.obtenerSesion())?.nombre, 'Prueba');

    await prefs.cerrarSesion();
    expect(await prefs.obtenerSesion(), isNull);
  });

  test('guarda el último filtro', () async {
    final prefs = PrefsService();
    expect(await prefs.obtenerFiltro(), 'Todas');

    await prefs.guardarFiltro('Libros');
    expect(await prefs.obtenerFiltro(), 'Libros');
  });

  test('alterna subastas seguidas', () async {
    final prefs = PrefsService();
    expect(await prefs.alternarSeguida('3'), isTrue);
    expect(await prefs.obtenerSeguidas(), ['3']);

    expect(await prefs.alternarSeguida('3'), isFalse);
    expect(await prefs.obtenerSeguidas(), isEmpty);
  });
}