
import 'package:flutter/material.dart';

import 'models/subasta.dart';
import 'pages/detalle_page.dart';
import 'pages/inicio_page.dart';
import 'pages/listas_page.dart';
import 'pages/login_page.dart';
import 'pages/publicar_page.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/usuario.dart';
import 'services/auth_service.dart';
import 'services/notificacion_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const SubastaSolidariaApp());
}

class SubastaSolidariaApp extends StatelessWidget {
  const SubastaSolidariaApp({super.key});

  static const Color vino = Color(0xFF8F1738);

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: vino,
      brightness: Brightness.light,
    );

    return MaterialApp(
      title: 'Subasta Solidaria',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFFFAF8F7),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: Color(0xFFE7DFDC),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: vino,
              width: 1.5,
            ),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: vino,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: vino,
            minimumSize: const Size.fromHeight(48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
      home: const AccesoApp(),
    );
  }
}

class AccesoApp extends StatefulWidget {
  const AccesoApp({super.key});

  @override
  State<AccesoApp> createState() => _AccesoAppState();
}

class _AccesoAppState extends State<AccesoApp> {
  final _auth = AuthService();
  late final Stream<Usuario?> _sesion = _auth.sesion;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Usuario?>(
      stream: _sesion,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final usuario = snapshot.data;
        if (usuario == null) return const LoginPage();

        return AplicacionPrincipal(
          usuario: usuario,
          onSalir: _auth.cerrarSesion,
        );
      },
    );
  }
}

class AplicacionPrincipal extends StatefulWidget {
  final Usuario usuario;
  final VoidCallback onSalir;

  const AplicacionPrincipal({
    super.key,
    required this.usuario,
    required this.onSalir,
  });

  @override
  State<AplicacionPrincipal> createState() =>
      _AplicacionPrincipalState();
}

class _AplicacionPrincipalState
    extends State<AplicacionPrincipal> {
  String get _usuarioId => widget.usuario.id;

  int _indice = 0;
  int _versionCatalogo = 0;

  Subasta? _seleccionada;
  Subasta? _subastaEnEdicion;

  final Set<String> _seguidas = {'1', '3', '5'};

  @override
  void initState() {
    super.initState();
    NotificacionService().iniciar(widget.usuario.id);
  }

  @override
  void dispose() {
    NotificacionService().detener();
    super.dispose();
  }

  void _abrir(Subasta subasta) {
    setState(() {
      _seleccionada = subasta;
    });
  }

  void _toggleSeguir(Subasta subasta) {
    setState(() {
      if (_seguidas.contains(subasta.id)) {
        _seguidas.remove(subasta.id);
      } else {
        _seguidas.add(subasta.id);
      }
    });
  }

  void _editarSubasta(Subasta subasta) {
    if (subasta.vendedorId != _usuarioId) {
      return;
    }

    setState(() {
      _subastaEnEdicion = subasta;
      _indice = 1;
    });
  }

  void _alGuardarPublicacion() {
    setState(() {
      _versionCatalogo++;
      _subastaEnEdicion = null;
      _indice = 2;
    });
  }

  void _cambiarSeccion(int value) {
    setState(() {
      _indice = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_seleccionada != null) {
      return DetallePage(
        subasta: _seleccionada!,
        usuarioId: _usuarioId,
        nombreUsuario: widget.usuario.nombre,
        onVolver: () {
          setState(() {
            _seleccionada = null;
          });
        },
        siguiendo: _seguidas.contains(_seleccionada!.id),
        onToggleSeguir: () {
          _toggleSeguir(_seleccionada!);
        },
      );
    }

    final pages = [
      InicioPage(
        onAbrir: _abrir,
        seguidas: _seguidas,
        onToggleSeguir: _toggleSeguir,
        refreshToken: _versionCatalogo,
      ),
      PublicarPage(
        key: ValueKey(_subastaEnEdicion?.id ?? 'nueva'),
        usuarioId: _usuarioId,
        subasta: _subastaEnEdicion,
        onGuardado: _alGuardarPublicacion,
      ),
      ListaSubastasPage(
        historial: false,
        onAbrir: _abrir,
        seguidas: _seguidas,
        onToggleSeguir: _toggleSeguir,
        usuarioId: _usuarioId,
        onEditar: _editarSubasta,
        refreshToken: _versionCatalogo,
      ),
      ListaSubastasPage(
        historial: true,
        onAbrir: _abrir,
        seguidas: _seguidas,
        onToggleSeguir: _toggleSeguir,
        usuarioId: _usuarioId,
        refreshToken: _versionCatalogo,
      ),
    ];

    final titles = [
      'Inicio',
      _subastaEnEdicion == null
          ? 'Publicar'
          : 'Editar publicación',
      'Siguiendo',
      'Historial',
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final ancho = constraints.maxWidth;

        // Tres configuraciones de navegación.
        final telefono = ancho < 600;
        final escritorio = ancho >= 1100;
        return Scaffold(
          appBar: AppBar(
            title: Text(titles[_indice]),
            actions: [
              IconButton(
                tooltip: 'Cerrar sesión',
                onPressed: widget.onSalir,
                icon: const Icon(Icons.logout),
              ),
              const SizedBox(width: 8),
            ],
          ),

          body: Row(
            children: [
              if (!telefono) ...[
                NavigationRail(
                  selectedIndex: _indice,
                  onDestinationSelected: _cambiarSeccion,
                  extended: escritorio,
                  minWidth: 76,
                  minExtendedWidth: 190,
                  labelType: escritorio
                      ? null
                      : NavigationRailLabelType.selected,
                  groupAlignment: -0.8,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: Text('Inicio'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add_box_outlined),
                      selectedIcon: Icon(Icons.add_box),
                      label: Text('Publicar'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: Text('Siguiendo'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.history),
                      selectedIcon: Icon(Icons.history),
                      label: Text('Historial'),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
              ],

              Expanded(
                child: IndexedStack(
                  index: _indice,
                  children: pages,
                ),
              ),
            ],
          ),

          bottomNavigationBar: telefono
              ? NavigationBar(
                  selectedIndex: _indice,
                  onDestinationSelected: _cambiarSeccion,
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Inicio',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.add_box_outlined),
                      selectedIcon: Icon(Icons.add_box),
                      label: 'Publicar',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.favorite_outline),
                      selectedIcon: Icon(Icons.favorite),
                      label: 'Siguiendo',
                    ),
                    NavigationDestination(
                      icon: Icon(Icons.history),
                      selectedIcon: Icon(Icons.history),
                      label: 'Historial',
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }
}
