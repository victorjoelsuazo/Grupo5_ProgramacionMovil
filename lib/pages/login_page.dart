import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _auth = AuthService();

  bool _registro = false;
  bool _verPassword = false;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _mensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(texto), backgroundColor: Colors.red),
    );
  }

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);
    try {
      if (_registro) {
        await _auth.registrar(
          nombre: _nombreCtrl.text,
          correo: _correoCtrl.text,
          contrasena: _passwordCtrl.text,
        );
      } else {
        await _auth.iniciarSesion(
          correo: _correoCtrl.text,
          contrasena: _passwordCtrl.text,
        );
      }
      // Si todo sale bien, main.dart detecta la sesión y cambia de pantalla.
    } on AuthException catch (e) {
      if (!mounted) return;
      _mensaje(e.mensaje);
    } catch (_) {
      if (!mounted) return;
      _mensaje('Ocurrió un error. Intenta de nuevo.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      height: 92,
                      width: 92,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: const Icon(
                        Icons.volunteer_activism,
                        color: Colors.white,
                        size: 52,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Subasta Solidaria',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cada oferta puede convertirse en una gran ayuda.',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 30),
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: false,
                          label: Text('Iniciar sesión'),
                        ),
                        ButtonSegment(
                          value: true,
                          label: Text('Registrarme'),
                        ),
                      ],
                      selected: {_registro},
                      onSelectionChanged: _cargando
                          ? null
                          : (value) =>
                              setState(() => _registro = value.first),
                    ),
                    const SizedBox(height: 22),
                    if (_registro) ...[
                      AppTextField(
                        label: 'Nombre completo',
                        icon: Icons.person_outline,
                        controller: _nombreCtrl,
                        validator: (value) =>
                            value == null || value.trim().length < 3
                                ? 'Ingresa tu nombre completo'
                                : null,
                      ),
                      const SizedBox(height: 14),
                    ],
                    AppTextField(
                      label: 'Correo electrónico',
                      icon: Icons.email_outlined,
                      controller: _correoCtrl,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) => value == null ||
                              !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                  .hasMatch(value.trim())
                          ? 'Ingresa un correo válido'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: !_verPassword,
                      validator: (value) => value == null || value.length < 6
                          ? 'La contraseña debe tener al menos 6 caracteres'
                          : null,
                      decoration: InputDecoration(
                        labelText: 'Contraseña',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () =>
                              setState(() => _verPassword = !_verPassword),
                          icon: Icon(
                            _verPassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    AppButton(
                      texto: _cargando
                          ? 'Procesando...'
                          : (_registro ? 'Crear cuenta' : 'Entrar'),
                      icono:
                          _registro ? Icons.person_add_alt_1 : Icons.login,
                      onPressed: _cargando ? null : _enviar,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tu cuenta se guarda de forma segura con Firebase Authentication.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}