import 'package:entrega_1/domain/models/comentario.dart';
import 'package:entrega_1/domain/models/disponibilidad_dia.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/boton_volver.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class EspacioDetalleScreen extends StatefulWidget {
  const EspacioDetalleScreen({super.key, required this.espacioId});

  final String espacioId;

  @override
  State<EspacioDetalleScreen> createState() => _EspacioDetalleScreenState();
}

class _EspacioDetalleScreenState extends State<EspacioDetalleScreen> {
  final _viewModel = EspaciosViewModel();
  late final PageController _galeriaController;
  late final Espacio? _espacio;
  late final List<Comentario> _comentarios;
  late final List<DisponibilidadDia> _disponibilidad;
  var _paginaGaleria = 0;

  void _volver() {
    if (context.canPop()) {
      context.pop();
      return;
    }

    context.go('/espacios');
  }

  @override
  void initState() {
    super.initState();
    _galeriaController = PageController();
    _espacio = _viewModel.obtenerPorId(widget.espacioId);
    _comentarios = _espacio == null
        ? <Comentario>[]
        : List<Comentario>.of(_viewModel.obtenerComentarios(widget.espacioId));
    _disponibilidad =
        _espacio == null
              ? []
              : List<DisponibilidadDia>.of(
                  _viewModel.obtenerDisponibilidad(widget.espacioId),
                )
          ..sort(
            (primero, segundo) =>
                primero.fecha.weekday.compareTo(segundo.fecha.weekday),
          );
  }

  @override
  void dispose() {
    _galeriaController.dispose();
    super.dispose();
  }

  List<String> get _imagenes {
    final espacio = _espacio!;
    if (espacio.imagenesAssets.isNotEmpty) {
      return espacio.imagenesAssets;
    }
    return [espacio.imagenAsset];
  }

  Future<void> _anadirOpinion() async {
    final textoController = TextEditingController();
    var puntuacion = 5;
    final texto = await showDialog<String>(
      context: context,
      useRootNavigator: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Texto(
            texto: 'Añadir opinión de prueba',
            tipo: TipoTexto.subtitle,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: textoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Comentario',
                  hintText: 'Comparte tu experiencia',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<int>(
                initialValue: puntuacion,
                decoration: const InputDecoration(labelText: 'Puntuación'),
                items: List.generate(
                  5,
                  (indice) => DropdownMenuItem(
                    value: indice + 1,
                    child: Texto(texto: '${indice + 1} / 5'),
                  ),
                ),
                onChanged: (valor) {
                  if (valor != null) {
                    setDialogState(() => puntuacion = valor);
                  }
                },
              ),
            ],
          ),
          actions: [
            Boton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              texto: 'Cancelar',
              tipo: TipoBoton.secundario,
            ),
            Boton(
              onPressed: () =>
                  Navigator.of(dialogContext).pop(textoController.text),
              texto: 'Añadir',
            ),
          ],
        ),
      ),
    );

    textoController.dispose();

    if (!mounted || texto == null || texto.trim().isEmpty) return;
    setState(() {
      _comentarios.add(
        Comentario(
          id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
          espacioId: _espacio!.id,
          autor: const Usuario(
            id: 'demo',
            nombre: 'Usuario demo',
            correo: 'demo@example.com',
          ),
          puntuacion: puntuacion,
          texto: texto.trim(),
          fecha: DateTime.now(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final espacio = _espacio;
    if (espacio == null) {
      return Scaffold(
        appBar: AppBar(leading: BotonVolver(onPressed: _volver)),
        body: const Center(child: Texto(texto: 'No se encontró el espacio.')),
      );
    }

    final media = espacio.mediaValoraciones(_comentarios);
    final precio = (espacio.precioHoraCentimos / 100).toStringAsFixed(2);

    return Scaffold(
      appBar: AppBar(
        leading: BotonVolver(onPressed: _volver),
        title: Texto(texto: espacio.nombre, tipo: TipoTexto.subtitle),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          _Galeria(
            imagenes: _imagenes,
            controller: _galeriaController,
            paginaActual: _paginaGaleria,
            onPaginaCambiada: (pagina) {
              setState(() => _paginaGaleria = pagina);
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Texto(texto: espacio.nombre, tipo: TipoTexto.title),
                const SizedBox(height: 12),
                _IconoTexto(
                  icono: Icons.location_on_outlined,
                  texto: espacio.ubicacion,
                ),
                _IconoTexto(
                  icono: Icons.groups_outlined,
                  texto: 'Aforo máximo: ${espacio.aforo} personas',
                ),
                const SizedBox(height: 16),
                Texto(texto: espacio.descripcion),
                const SizedBox(height: 20),
                _Seccion(
                  titulo: 'Actividades admitidas',
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: espacio.actividades
                        .map(
                          (actividad) => Chip(label: Texto(texto: actividad)),
                        )
                        .toList(),
                  ),
                ),
                _Seccion(
                  titulo: 'Equipamiento y servicios',
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      ...espacio.equipamiento.map(
                        (elemento) => _ElementoIcono(
                          icono: Icons.check_circle_outline,
                          texto: elemento,
                        ),
                      ),
                      ...espacio.serviciosDisponibles.map(
                        (servicio) => _ElementoIcono(
                          icono: Icons.add_circle_outline,
                          texto: servicio.nombre,
                        ),
                      ),
                    ],
                  ),
                ),
                _Seccion(
                  titulo: 'Precio y contacto',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Texto(
                        texto: '$precio € / hora',
                        tipo: TipoTexto.destacado,
                      ),
                      const SizedBox(height: 12),
                      _IconoTexto(
                        icono: Icons.person_outline,
                        texto: espacio.contacto.nombre,
                      ),
                      _IconoTexto(
                        icono: Icons.phone_outlined,
                        texto: espacio.contacto.telefono,
                      ),
                      _IconoTexto(
                        icono: Icons.email_outlined,
                        texto: espacio.contacto.correo,
                      ),
                    ],
                  ),
                ),
                _Seccion(
                  titulo: 'Horario y condiciones',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _IconoTexto(
                        icono: Icons.schedule_outlined,
                        texto: espacio.horario,
                      ),
                      const SizedBox(height: 8),
                      Texto(texto: espacio.condicionesUso),
                      const SizedBox(height: 8),
                      Texto(
                        texto: 'Web: ${espacio.sitioWeb ?? 'Sin sitio web'}',
                      ),
                    ],
                  ),
                ),
                _Seccion(
                  titulo: 'Disponibilidad semanal',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Texto(
                        texto: 'Horarios disponibles de lunes a domingo.',
                      ),
                      const SizedBox(height: 12),
                      ..._disponibilidad.map(
                        (dia) => _DisponibilidadDia(dia: dia),
                      ),
                    ],
                  ),
                ),
                _Seccion(
                  titulo: 'Opiniones',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (media == null)
                        const Texto(texto: 'Sin valoraciones')
                      else
                        Texto(
                          texto:
                              '${media.toStringAsFixed(1)} / 5 · '
                              '${_comentarios.length} valoraciones',
                          tipo: TipoTexto.subtitle,
                        ),
                      const SizedBox(height: 12),
                      ..._comentarios.map((comentario) {
                        return _Opinion(comentario: comentario);
                      }),
                      Boton(
                        onPressed: _anadirOpinion,
                        texto: 'Añadir opinión de prueba',
                        tipo: TipoBoton.secundario,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: Boton(
                    onPressed: () => context.go('/reserva/${espacio.id}'),
                    texto: 'Reservar',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Galeria extends StatelessWidget {
  const _Galeria({
    required this.imagenes,
    required this.controller,
    required this.paginaActual,
    required this.onPaginaCambiada,
  });

  final List<String> imagenes;
  final PageController controller;
  final int paginaActual;
  final ValueChanged<int> onPaginaCambiada;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 240,
          child: PageView.builder(
            controller: controller,
            itemCount: imagenes.length,
            onPageChanged: onPaginaCambiada,
            itemBuilder: (context, index) => Image.asset(
              imagenes[index],
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => ColoredBox(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(
                  Icons.image_outlined,
                  size: 64,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            imagenes.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: index == paginaActual ? 22 : 8,
              height: 8,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: index == paginaActual
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion({required this.titulo, required this.child});

  final String titulo;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Texto(texto: titulo, tipo: TipoTexto.subtitle),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _IconoTexto extends StatelessWidget {
  const _IconoTexto({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(child: Texto(texto: texto)),
        ],
      ),
    );
  }
}

class _ElementoIcono extends StatelessWidget {
  const _ElementoIcono({required this.icono, required this.texto});

  final IconData icono;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 145,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, size: 20, color: Theme.of(context).colorScheme.secondary),
          const SizedBox(width: 6),
          Expanded(child: Texto(texto: texto)),
        ],
      ),
    );
  }
}

class _DisponibilidadDia extends StatelessWidget {
  const _DisponibilidadDia({required this.dia});

  final DisponibilidadDia dia;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final franjasDisponibles = dia.franjas
        .where((franja) => franja.disponible)
        .toList();

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 92,
              child: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Texto(
                  texto: _nombreDia(dia.fecha.weekday),
                  tipo: TipoTexto.subtitle,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: franjasDisponibles.isEmpty
                  ? Text(
                      'Sin horario disponible',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    )
                  : Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: franjasDisponibles
                          .map(
                            (franja) => Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.schedule_outlined,
                                    size: 16,
                                    color: colorScheme.onPrimaryContainer,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${_hora(franja.inicio)} – '
                                    '${_hora(franja.fin)}',
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: colorScheme.onPrimaryContainer,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String _nombreDia(int dia) => const [
    'Lunes',
    'Martes',
    'Miércoles',
    'Jueves',
    'Viernes',
    'Sábado',
    'Domingo',
  ][dia - 1];

  static String _hora(DateTime fecha) {
    return '${fecha.hour.toString().padLeft(2, '0')}:'
        '${fecha.minute.toString().padLeft(2, '0')}';
  }
}

class _Opinion extends StatelessWidget {
  const _Opinion({required this.comentario});

  final Comentario comentario;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Texto(texto: comentario.autor.nombre, tipo: TipoTexto.subtitle),
            const SizedBox(height: 4),
            Texto(
              texto:
                  '${'★' * comentario.puntuacion} · ${_fecha(comentario.fecha)}',
            ),
            const SizedBox(height: 6),
            Texto(texto: comentario.texto),
          ],
        ),
      ),
    );
  }

  static String _fecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/'
        '${fecha.month.toString().padLeft(2, '0')}/'
        '${fecha.year}';
  }
}
