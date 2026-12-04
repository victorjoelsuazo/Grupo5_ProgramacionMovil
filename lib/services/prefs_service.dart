import 'package:shared_preferences/shared_preferences.dart';

import '../models/usuario.dart';

class PrefsService {
  static const _kId = 'sesion_id';
  static const _kNombre = 'sesion_nombre';
  static const _kCorreo = 'sesion_correo';
  static const _kFiltro = 'ultimo_filtro';
  static const _kSeguidas = 'subastas_seguidas';

  // ---------- Sesión simulada ----------

  Future<void> guardarSesion(Usuario usuario) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kId, usuario.id);
    await prefs.setString(_kNombre, usuario.nombre);
    await prefs.setString(_kCorreo, usuario.correo);
  }

  Future<Usuario?> obtenerSesion() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString(_kId);
    if (id == null) return null;
    return Usuario(
      id: id,
      nombre: prefs.getString(_kNombre) ?? '',
      correo: prefs.getString(_kCorreo) ?? '',
    );
  }

  Future<void> cerrarSesion() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kId);
    await prefs.remove(_kNombre);
    await prefs.remove(_kCorreo);
  }

  // ---------- Último filtro (categoría) ----------

  Future<void> guardarFiltro(String filtro) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kFiltro, filtro);
  }

  Future<String> obtenerFiltro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kFiltro) ?? 'Todas';
  }

  // ---------- Subastas seguidas ----------

  Future<List<String>> obtenerSeguidas() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_kSeguidas) ?? [];
  }

  // Devuelve true si quedó seguida, false si se dejó de seguir.
  Future<bool> alternarSeguida(String subastaId) async {
    final prefs = await SharedPreferences.getInstance();
    final seguidas = prefs.getStringList(_kSeguidas) ?? [];
    final ahoraSigue = !seguidas.contains(subastaId);
    if (ahoraSigue) {
      seguidas.add(subastaId);
    } else {
      seguidas.remove(subastaId);
    }
    await prefs.setStringList(_kSeguidas, seguidas);
    return ahoraSigue;
  }
}