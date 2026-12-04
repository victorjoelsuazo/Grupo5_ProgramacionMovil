
import 'package:flutter/material.dart';

import '../models/subasta.dart';
import '../services/subasta_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

class PublicarPage extends StatefulWidget {
  final Subasta? subasta;
  final String usuarioId;
  final VoidCallback? onGuardado;

  const PublicarPage({
    super.key,
    this.subasta,
    this.usuarioId = 'u_demo',
    this.onGuardado,
  });

  @override
  State<PublicarPage> createState() => _PublicarPageState();
}

class _PublicarPageState extends State<PublicarPage> {
  final _key = GlobalKey<FormState>();
  final _titulo = TextEditingController();
  final _descripcion = TextEditingController();
  final _precio = TextEditingController();

  String _categoria = 'Hogar';
  String _imagen = 'assets/images/silla.png';
  bool _guardando = false;

  bool get _esEdicion => widget.subasta != null;

  final Map<String, String> _imagenes = const {
    'assets/images/silla.png': 'Silla',
    'assets/images/camara.png': 'Cámara',
    'assets/images/bicicleta.png': 'Bicicleta',
    'assets/images/reloj.png': 'Reloj',
    'assets/images/libros.png': 'Libros',
    'assets/images/guitarra.png': 'Guitarra',
  };

  @override
  void initState() {
    super.initState();

    final subasta = widget.subasta;

    if (subasta != null) {
      _titulo.text = subasta.titulo;
      _descripcion.text = subasta.descripcion;
      _precio.text = subasta.ofertaInicial.toStringAsFixed(2);
      _categoria = subasta.categoria;

      if (_imagenes.containsKey(subasta.imagen)) {
        _imagen = subasta.imagen;
      }
    }
  }

  @override
  void dispose() {
    _titulo.dispose();
    _descripcion.dispose();
    _precio.dispose();
    super.dispose();
  }

  Future<void> _guardarSubasta() async {
    if (!_key.currentState!.validate()) return;

    if (_esEdicion && widget.subasta!.vendedorId != widget.usuarioId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No puedes editar una publicación de otro usuario.'),
        ),
      );
      return;
    }

    final precio = double.tryParse(_precio.text.trim());

    if (precio == null || precio <= 0) return;

    setState(() {
      _guardando = true;
    });

    try {
      final servicio = SubastaService();

      if (_esEdicion) {
        final actualizada = widget.subasta!.copyWith(
          titulo: _titulo.text.trim(),
          descripcion: _descripcion.text.trim(),
          imagen: _imagen,
          ofertaInicial: precio,
          categoria: _categoria,
        );

        await servicio.actualizarSubasta(actualizada);
      } else {
        final nuevaSubasta = Subasta(
          id: DateTime.now().microsecondsSinceEpoch.toString(),
          titulo: _titulo.text.trim(),
          descripcion: _descripcion.text.trim(),
          imagen: _imagen,
          ofertaActual: precio,
          ofertaInicial: precio,
          ofertas: 0,
          fechaCierre: DateTime.now().add(const Duration(days: 7)),
          vendedorId: widget.usuarioId,
          categoria: _categoria,
        );

        await servicio.publicarSubasta(nuevaSubasta);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _esEdicion
                ? '¡Tu publicación se actualizó correctamente!'
                : '¡Tu publicación se compartió correctamente! ❤️',
          ),
        ),
      );

      widget.onGuardado?.call();

      if (!_esEdicion) {
        _key.currentState!.reset();
        _titulo.clear();
        _descripcion.clear();
        _precio.clear();

        setState(() {
          _categoria = 'Hogar';
          _imagen = 'assets/images/silla.png';
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No pudimos guardar la publicación: ${e.toString()}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: Form(
            key: _key,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  _esEdicion
                      ? 'Edita tu publicación'
                      : '¡Comparte algo especial! ❤️',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  _esEdicion
                      ? 'Actualiza la información de tu artículo.'
                      : 'Cada artículo que compartes puede convertirse en '
                          'una oportunidad para alguien más. '
                          '¡Gracias por ser parte de esta causa!',
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.asset(
                    _imagen,
                    height: 190,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _imagen,
                  decoration: const InputDecoration(
                    labelText: 'Elige una imagen para tu donación',
                    prefixIcon: Icon(Icons.image_outlined),
                  ),
                  items: _imagenes.entries.map((entry) {
                    return DropdownMenuItem<String>(
                      value: entry.key,
                      child: Text(entry.value),
                    );
                  }).toList(),
                  onChanged: _guardando
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _imagen = value);
                          }
                        },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: '¿Qué artículo quieres compartir?',
                  icon: Icons.inventory_2_outlined,
                  controller: _titulo,
                  validator: (value) =>
                      value == null || value.trim().length < 3
                          ? 'Cuéntanos el nombre del artículo (mínimo 3 caracteres).'
                          : null,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'Cuéntanos un poquito más sobre tu artículo',
                  icon: Icons.description_outlined,
                  controller: _descripcion,
                  maxLines: 3,
                  validator: (value) =>
                      value == null || value.trim().length < 10
                          ? 'Agrega un poquito más de información (mínimo 10 caracteres).'
                          : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: '¿En qué categoría lo encontramos?',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: const [
                    'Hogar',
                    'Tecnología',
                    'Deportes',
                    'Accesorios',
                    'Libros',
                    'Música',
                  ].map((value) {
                    return DropdownMenuItem(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: _guardando
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _categoria = value);
                          }
                        },
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: '¿Con cuánto te gustaría iniciar la subasta? (L)',
                  icon: Icons.payments_outlined,
                  controller: _precio,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');

                    if (amount == null || amount <= 0) {
                      return 'Indica un monto inicial mayor que cero para continuar.';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'El precio inicial es el punto de partida: las personas '
                  'podrán realizar ofertas durante la subasta.',
                ),
                const SizedBox(height: 22),
                AppButton(
                  texto: _guardando
                      ? 'Guardando...'
                      : _esEdicion
                          ? 'Guardar cambios'
                          : 'Compartir mi donación',
                  icono: _guardando
                      ? Icons.hourglass_top
                      : Icons.check_circle_outline,
                  onPressed: _guardando ? null : _guardarSubasta,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
