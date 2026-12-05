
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
          content: Text(
            'No podés editar una publicación de otra persona.',
          ),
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
          fechaCierre: DateTime.now().add(
            const Duration(days: 7),
          ),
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
                ? '¡Los cambios de tu publicación se guardaron correctamente!'
                : '¡Tu donación ya está publicada! Gracias por sumarte ❤️',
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
            _esEdicion
                ? 'No pudimos actualizar tu publicación. Intentá nuevamente.'
                : 'No pudimos publicar tu donación. Intentá nuevamente.',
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
    final tema = Theme.of(context);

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
                      ? 'Actualizá tu publicación'
                      : '¡Dale una segunda oportunidad a ese artículo! ❤️',
                  style: tema.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  _esEdicion
                      ? 'Actualizá los detalles de tu artículo para que las personas interesadas tengan información clara.'
                      : 'Lo que ya no necesitás puede convertirse en algo especial para otra persona. ¡Gracias por sumarte!',
                  style: tema.textTheme.bodyMedium,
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
                    labelText: 'Agregá una imagen de tu artículo',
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
                  label: '¿Qué artículo estás donando?',
                  icon: Icons.inventory_2_outlined,
                  controller: _titulo,
                  validator: (value) =>
                      value == null || value.trim().length < 3
                          ? 'Ingresá el nombre del artículo (mínimo 3 caracteres).'
                          : null,
                ),

                const SizedBox(height: 14),

                AppTextField(
                  label: 'Contanos más sobre tu artículo',
                  icon: Icons.description_outlined,
                  controller: _descripcion,
                  maxLines: 3,
                  validator: (value) =>
                      value == null || value.trim().length < 10
                          ? 'La descripción debe tener al menos 10 caracteres.'
                          : null,
                ),

                const SizedBox(height: 6),

                Text(
                  'Compartí sus características, estado y otros detalles importantes.',
                  style: tema.textTheme.bodySmall,
                ),

                const SizedBox(height: 14),

                DropdownButtonFormField<String>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Seleccioná una categoría',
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
                  label: '¿Cuál será el monto inicial de la subasta? (L)',
                  icon: Icons.payments_outlined,
                  controller: _precio,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: (value) {
                    final amount = double.tryParse(value?.trim() ?? '');

                    if (amount == null || amount <= 0) {
                      return 'Ingresá un monto inicial válido, mayor que cero.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 8),

                Text(
                  'Este será el monto de partida. Las personas interesadas podrán realizar ofertas para llevarse tu artículo.',
                  style: tema.textTheme.bodySmall,
                ),

                const SizedBox(height: 24),

                AppButton(
                  texto: _guardando
                      ? 'Publicando tu donación...'
                      : _esEdicion
                          ? 'Guardar cambios'
                          : 'Publicar mi donación ❤️',
                  icono: _guardando
                      ? Icons.hourglass_top
                      : Icons.volunteer_activism_outlined,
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
