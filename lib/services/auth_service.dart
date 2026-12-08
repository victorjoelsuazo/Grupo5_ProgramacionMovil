import 'package:firebase_auth/firebase_auth.dart';

import '../models/usuario.dart';

class AuthException implements Exception {
  final String mensaje;

  AuthException(this.mensaje);

  @override
  String toString() => mensaje;
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Usuario? _aUsuario(User? u) {
    if (u == null) return null;

    final nombre = (u.displayName ?? '').trim();
    return Usuario(
      id: u.uid,
      nombre: nombre.isNotEmpty ? nombre : (u.email ?? 'Usuario').split('@').first,
      correo: u.email ?? '',
    );
  }

  // Emite el usuario actual y cada cambio de sesión (null = sin sesión).
  Stream<Usuario?> get sesion => _auth.userChanges().map(_aUsuario);

  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
      await cred.user!.updateDisplayName(nombre.trim());
      await cred.user!.reload();
      return _aUsuario(_auth.currentUser)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensaje(e.code));
    }
  }

  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: correo.trim(),
        password: contrasena,
      );
      return _aUsuario(cred.user)!;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mensaje(e.code));
    }
  }

  Future<void> cerrarSesion() => _auth.signOut();

  String _mensaje(String codigo) {
    return switch (codigo) {
      'invalid-email' => 'El correo no es válido.',
      'user-not-found' ||
      'wrong-password' ||
      'invalid-credential' =>
        'Correo o contraseña incorrectos.',
      'email-already-in-use' =>
        'Ese correo ya está registrado. Inicia sesión.',
      'weak-password' =>
        'La contraseña es muy débil. Usa al menos 6 caracteres.',
      'network-request-failed' =>
        'Sin conexión. Revisa tu internet e intenta de nuevo.',
      'too-many-requests' =>
        'Demasiados intentos. Espera un momento e intenta de nuevo.',
      'user-disabled' => 'Esta cuenta está deshabilitada.',
      _ => 'No se pudo completar la operación. Intenta de nuevo.',
    };
  }
}