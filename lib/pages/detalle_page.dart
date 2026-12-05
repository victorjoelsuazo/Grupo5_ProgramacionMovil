import 'package:flutter/material.dart';

import '../models/oferta.dart';
import '../models/subasta.dart';
import '../services/subasta_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/contador_regresivo.dart';

class DetallePage extends StatefulWidget {
  final Subasta subasta;
  final VoidCallback onVolver;
  final bool siguiendo;
  final VoidCallback onToggleSeguir;
  final String usuarioId;

  const DetallePage({
    super.key,
    required this.subasta,
    required this.onVolver,
    required this.siguiendo,
    required this.onToggleSeguir,
    this.usuarioId = 'u_demo',
  });

  @override
  State<DetallePage> createState() => _DetallePageState();
}

class _DetallePageState extends State<DetallePage> {
  final _servicio = SubastaService();
  final _formKey = GlobalKey<FormState>();
  final _montoCtrl = TextEditingController();

  late final Stream<Subasta?> _subastaStream;
  late final Stream<Duration> _tiempoStream;
  late final Stream<List<Oferta>> _ofertasStream;
  Future<Oferta?>? _ganadorFuture;
  bool _enviando = false;

  @override
  void initState() {
    super.initState();
    final id = widget.subasta.id;
    _subastaStream = _servicio.subastaEnVivo(id);
    _tiempoStream = _servicio.tiempoRestante(widget.subasta.fechaCierre);
    _ofertasStream = _servicio.ofertasEnVivo(id);
  }

  @override
  void dispose() {
    _montoCtrl.dispose();
    super.dispose();
  }

  Duration _restoInicial(DateTime cierre) {
    final d = cierre.difference(DateTime.now());
    return d.isNegative ? Duration.zero : d;
  }

  void _mensaje(String texto, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(texto),
        backgroundColor: error ? Colors.red : null,
      ),
    );
  }

  String? _validarMonto(String? valor, double actual) {
    final monto = double.tryParse((valor ?? '').trim());
    if (monto == null) return 'Ingresá un monto válido';
    if (monto <= actual) {
      return 'Tu aporte debe ser mayor a L ${actual.toStringAsFixed(0)}';
    }
    return null;
  }

  Future<void> _ofertar(Subasta subasta) async {
    if (!_formKey.currentState!.validate()) return;
    final monto = double.parse(_montoCtrl.text.trim());

    setState(() => _enviando = true);
    try {
      await _servicio.ofertar(
        subastaId: subasta.id,
        usuarioId: widget.usuarioId,
        nombreUsuario: 'Usuario demo',
        monto: monto,
      );
      if (!mounted) return;
      _montoCtrl.clear();
      _mensaje('¡Tu oferta ya está participando! Gracias por apoyar ❤️');
    } on OfertaInvalidaException catch (e) {
      if (!mounted) return;
      _mensaje(e.mensaje, error: true);
    } catch (_) {
      if (!mounted) return;
      _mensaje(
          'No pudimos registrar tu oferta. Intentá de nuevo en un momento.',
          error: true);
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Subasta?>(
      stream: _subastaStream,
      initialData: widget.subasta,
      builder: (context, snapshot) {
        final subasta = snapshot.data;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Conocé esta donación'),
            leading: IconButton(
              onPressed: widget.onVolver,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          body: subasta == null ? _subastaNoDisponible() : _contenido(subasta),
        );
      },
    );
  }

  Widget _subastaNoDisponible() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.search_off, size: 48),
            const SizedBox(height: 12),
            const Text('Esta donación ya no está disponible.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: widget.onVolver,
              child: const Text('Volver a las donaciones'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contenido(Subasta s) {
    final tema = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.asset(s.imagen, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                s.titulo,
                style: tema.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(s.descripcion),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: widget.onToggleSeguir,
                icon: Icon(
                  widget.siguiendo ? Icons.favorite : Icons.favorite_border,
                ),
                label: Text(
                  widget.siguiendo
                      ? 'Esta donación te interesa ❤️'
                      : 'Quiero apoyar esta donación ❤️',
                ),
              ),
              const SizedBox(height: 22),
              StreamBuilder<Duration>(
                stream: _tiempoStream,
                initialData: _restoInicial(s.fechaCierre),
                builder: (context, snapTiempo) {
                  final resto = snapTiempo.data ?? Duration.zero;
                  final cerrada = resto == Duration.zero;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _tarjetaOferta(s, resto),
                      const SizedBox(height: 18),
                      if (cerrada) _resultado(s) else _formulario(s),
                    ],
                  );
                },
              ),
              const SizedBox(height: 22),
              _listaOfertas(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaOferta(Subasta s, Duration resto) {
    final tema = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('APORTE ACTUAL'),
            Text(
              'L ${s.ofertaActual.toStringAsFixed(0)}',
              style: tema.textTheme.headlineLarge?.copyWith(
                color: tema.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.gavel, size: 18),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${s.ofertas} personas ya participaron',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                ContadorRegresivo(resto: resto),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _formulario(Subasta s) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          AppTextField(
            label: 'Tu aporte en lempiras',
            icon: Icons.payments_outlined,
            controller: _montoCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: false),
            validator: (v) => _validarMonto(v, s.ofertaActual),
          ),
          const SizedBox(height: 12),
          AppButton(
            texto: _enviando ? 'Registrando...' : '¡Quiero apoyar!',
            icono: Icons.gavel,
            onPressed: _enviando ? null : () => _ofertar(s),
          ),
        ],
      ),
    );
  }

  Widget _resultado(Subasta s) {
    _ganadorFuture ??= _servicio.obtenerGanador(s.id);
    final tema = Theme.of(context);
    return Card(
      color: tema.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: FutureBuilder<Oferta?>(
          future: _ganadorFuture,
          builder: (context, snapshot) {
            final String texto;
            if (snapshot.connectionState != ConnectionState.done) {
              texto = 'Estamos preparando el resultado...';
            } else if (snapshot.hasError) {
              texto =
                  'No pudimos obtener el resultado. Intentá de nuevo más tarde.';
            } else if (snapshot.data == null) {
              texto =
                  'Esta donación terminó sin ofertas. ¡Gracias por llegar hasta aquí!';
            } else {
              final g = snapshot.data!;
              final nombre =
                  g.usuarioId == widget.usuarioId ? 'Tú' : g.nombreUsuario;
              texto =
                  '¡Gracias, $nombre! Tu aporte fue de L ${g.monto.toStringAsFixed(0)}.';
            }

            return Row(
              children: [
                const Icon(Icons.emoji_events),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¡Esta historia llegó a su cierre!',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(texto),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _listaOfertas() {
    final tema = Theme.of(context);
    return StreamBuilder<List<Oferta>>(
      stream: _ofertasStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('No pudimos cargar las participaciones.');
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final ofertas = snapshot.data!.reversed.toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personas que están apoyando',
              style: tema.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (ofertas.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text(
                    'Todavía no hay aportes. ¡Podés ser la primera persona en apoyar! ❤️'),
              )
            else
              for (var i = 0; i < ofertas.length; i++)
                _filaOferta(ofertas[i], i == 0),
          ],
        );
      },
    );
  }

  Widget _filaOferta(Oferta o, bool lider) {
    final tema = Theme.of(context);
    final propia = o.usuarioId == widget.usuarioId;
    final hora =
        '${o.fecha.hour.toString().padLeft(2, '0')}:${o.fecha.minute.toString().padLeft(2, '0')}';

    // La clave estable permite que Flutter conserve las filas existentes
    // y anime únicamente las ofertas que se incorporan al stream.
    final claveOferta =
        '${o.usuarioId}_${o.fecha.microsecondsSinceEpoch}_${o.monto}';

    return TweenAnimationBuilder<double>(
      key: ValueKey(claveOferta),
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (context, progreso, child) {
        return Opacity(
          opacity: progreso,
          child: Transform.translate(
            offset: Offset(0, 18 * (1 - progreso)),
            child: Transform.scale(
              scale: 0.97 + (0.03 * progreso),
              alignment: Alignment.topCenter,
              child: child,
            ),
          ),
        );
      },
      child: Card(
        child: ListTile(
          leading: CircleAvatar(child: Text(o.nombreUsuario[0])),
          title: Text(propia ? 'Tú' : o.nombreUsuario),
          subtitle: Text(hora),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (lider)
                const Padding(
                  padding: EdgeInsets.only(right: 6),
                  child: Icon(Icons.emoji_events, size: 18),
                ),
              Text(
                'L ${o.monto.toStringAsFixed(0)}',
                style: tema.textTheme.titleMedium?.copyWith(
                  color: tema.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
