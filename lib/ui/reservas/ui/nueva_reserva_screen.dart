import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/precio_reserva.dart';
import 'package:entrega_1/domain/models/servicio_extra.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({super.key, required this.espacioId, this.borrador});

  final String espacioId;
  final ReservaBorrador? borrador;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  final _viewModel = EspaciosViewModel();
  final _formKey = GlobalKey<FormState>();
  final _fechaKey = GlobalKey<FormFieldState<DateTime>>();
  final _inicioKey = GlobalKey<FormFieldState<TimeOfDay>>();
  final _finKey = GlobalKey<FormFieldState<TimeOfDay>>();
  late final Espacio? _espacio;
  String? _actividad;
  late DateTime _fecha;
  late TimeOfDay _inicio;
  late TimeOfDay _fin;
  late final TextEditingController _asistentesController;
  final _serviciosSeleccionados = <String>{};
  late final DateTime _fechaInicial;
  late final String? _actividadInicial;
  late final TimeOfDay _inicioInicial;
  late final TimeOfDay _finInicial;
  late final String _asistentesIniciales;
  late final Set<String> _serviciosIniciales;
  var _redireccionandoTrasPop = false;

  @override
  void initState() {
    super.initState();
    final espacio = _viewModel.obtenerPorId(widget.espacioId);
    _espacio = espacio;
    final borrador = widget.borrador;
    if (borrador != null) {
      _actividad = borrador.actividad;
      _fecha = DateTime(
        borrador.inicio.year,
        borrador.inicio.month,
        borrador.inicio.day,
      );
      _inicio = TimeOfDay.fromDateTime(borrador.inicio);
      _fin = TimeOfDay.fromDateTime(borrador.fin);
      _asistentesController = TextEditingController(
        text: '${borrador.asistentes}',
      );
      _serviciosSeleccionados.addAll(borrador.servicioIds);
    } else {
      if (espacio != null && espacio.actividades.isNotEmpty) {
        _actividad = espacio.actividades.first;
      }
      final siguienteDia = DateTime.now().add(const Duration(days: 1));
      _fecha = DateTime(
        siguienteDia.year,
        siguienteDia.month,
        siguienteDia.day,
      );
      _inicio = const TimeOfDay(hour: 10, minute: 0);
      _fin = const TimeOfDay(hour: 12, minute: 0);
      _asistentesController = TextEditingController(text: '1');
    }

    _fechaInicial = _fecha;
    _actividadInicial = _actividad;
    _inicioInicial = _inicio;
    _finInicial = _fin;
    _asistentesIniciales = _asistentesController.text;
    _serviciosIniciales = Set.of(_serviciosSeleccionados);
  }

  bool get _hayCambios =>
      _fecha != _fechaInicial ||
      _actividad != _actividadInicial ||
      _inicio != _inicioInicial ||
      _fin != _finInicial ||
      _asistentesController.text != _asistentesIniciales ||
      _serviciosSeleccionados.length != _serviciosIniciales.length ||
      !_serviciosSeleccionados.containsAll(_serviciosIniciales);

  DateTime get _inicioDateTime => _combinar(_fecha, _inicio);
  DateTime get _finDateTime => _combinar(_fecha, _fin);
  int get _duracionHoras => _finDateTime.difference(_inicioDateTime).inHours;

  @override
  void dispose() {
    _asistentesController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha() async {
    final fecha = await showDatePicker(
      context: context,
      firstDate: DateUtils.dateOnly(DateTime.now()),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDate: _fecha,
    );
    if (fecha != null) {
      setState(() => _fecha = DateUtils.dateOnly(fecha));
      _fechaKey.currentState?.didChange(_fecha);
      _inicioKey.currentState?.validate();
      _finKey.currentState?.validate();
    }
  }

  Future<void> _seleccionarHora({required bool inicio}) async {
    final hora = await showTimePicker(
      context: context,
      initialTime: inicio ? _inicio : _fin,
    );
    if (hora == null) return;
    setState(() {
      if (inicio) {
        _inicio = hora;
      } else {
        _fin = hora;
      }
    });
    (inicio ? _inicioKey : _finKey).currentState?.didChange(hora);
    _finKey.currentState?.validate();
  }

  String? _validarInicio(TimeOfDay? hora) {
    if (hora == null) return 'Selecciona la hora de inicio.';
    if (hora.minute != 0) return 'La hora de inicio debe estar en punto.';
    if (!_inicioDateTime.isAfter(DateTime.now())) {
      return 'La fecha y hora de inicio deben ser futuras.';
    }
    return null;
  }

  String? _validarFin(TimeOfDay? hora) {
    if (hora == null) return 'Selecciona la hora de fin.';
    if (hora.minute != 0) return 'La hora de fin debe estar en punto.';
    if (!hora.isAfter(_inicio)) {
      return 'La hora de fin debe ser posterior al inicio.';
    }
    if (_finDateTime.difference(_inicioDateTime).inMinutes < 60) {
      return 'La duración mínima es de una hora.';
    }
    return null;
  }

  String? _validarFecha(DateTime? fecha) {
    if (fecha == null) return 'Selecciona una fecha.';
    if (DateUtils.dateOnly(fecha)
        .isBefore(DateUtils.dateOnly(DateTime.now()))) {
      return 'La fecha no puede estar en el pasado.';
    }
    return null;
  }

  String? _validarAsistentes(String? valor) {
    final asistentes = int.tryParse(valor?.trim() ?? '');
    if (asistentes == null) return 'Introduce un número entero de asistentes.';
    final aforo = _espacio?.aforo ?? 0;
    if (asistentes < 1 || asistentes > aforo) {
      return 'El número debe estar entre 1 y $aforo.';
    }
    return null;
  }

  Future<bool> _confirmarDescarte() async {
    if (!_hayCambios) return true;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Texto(
              texto: 'Descartar cambios',
              tipo: TipoTexto.subtitle,
            ),
            content: const Texto(
              texto: 'Los datos introducidos se perderán. ¿Quieres continuar?',
            ),
            actions: [
              TextButton(
                onPressed: () => context.pop(false),
                child: const Text('Seguir editando'),
              ),
              TextButton(
                onPressed: () => context.pop(true),
                child: const Text('Descartar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _volverAlDetalle() async {
    if (await _confirmarDescarte() && mounted) {
      context.go('/espacios/${widget.espacioId}');
    }
  }

  void _limpiar() async {
    if (!await _confirmarDescarte() || !mounted) return;
    final espacio = _espacio;
    setState(() {
      _actividad = espacio == null || espacio.actividades.isEmpty
          ? null
          : espacio.actividades.first;
      final siguienteDia = DateTime.now().add(const Duration(days: 1));
      _fecha = DateTime(
        siguienteDia.year,
        siguienteDia.month,
        siguienteDia.day,
      );
      _inicio = const TimeOfDay(hour: 10, minute: 0);
      _fin = const TimeOfDay(hour: 12, minute: 0);
      _asistentesController.text = '1';
      _serviciosSeleccionados.clear();
    });
    _formKey.currentState?.reset();
    _fechaKey.currentState?.didChange(_fecha);
    _inicioKey.currentState?.didChange(_inicio);
    _finKey.currentState?.didChange(_fin);
  }

  void _continuar() {
    FocusScope.of(context).unfocus();
    final valido = _formKey.currentState!.validate();
    _fechaKey.currentState?.validate();
    _inicioKey.currentState?.validate();
    _finKey.currentState?.validate();
    if (!valido ||
        _fechaKey.currentState?.hasError == true ||
        _inicioKey.currentState?.hasError == true ||
        _finKey.currentState?.hasError == true) {
      return;
    }
    final espacio = _espacio;
    final actividad = _actividad;
    final asistentes = int.tryParse(_asistentesController.text.trim());
    if (espacio == null || actividad == null || asistentes == null) return;

    final original = widget.borrador;
    final borrador = original == null
        ? ReservaBorrador.crear(
            espacioId: espacio.id,
            actividad: actividad,
            inicio: _inicioDateTime,
            fin: _finDateTime,
            asistentes: asistentes,
            servicioIds: _serviciosSeleccionados.toList(),
          )
        : ReservaBorrador(
            id: original.id,
            espacioId: espacio.id,
            actividad: actividad,
            inicio: _inicioDateTime,
            fin: _finDateTime,
            asistentes: asistentes,
            servicioIds: _serviciosSeleccionados.toList(),
          );
    context.go('/reserva/${espacio.id}/revision', extra: borrador);
  }

  @override
  Widget build(BuildContext context) {
    final espacio = _espacio;
    if (espacio == null) {
      return Scaffold(
        appBar: AppBar(title: const Texto(texto: 'Nueva reserva')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Texto(texto: 'No se encontró el espacio.'),
              TextButton(
                onPressed: () => context.go('/espacios'),
                child: const Text('Volver a espacios'),
              ),
            ],
          ),
        ),
      );
    }

    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _redireccionandoTrasPop) return;
        _redireccionandoTrasPop = true;
        _volverAlDetalle().whenComplete(() {
          _redireccionandoTrasPop = false;
        });
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Volver al detalle',
            onPressed: _volverAlDetalle,
            icon: const Icon(Icons.arrow_back),
          ),
          title: const Texto(texto: 'Nueva reserva', tipo: TipoTexto.subtitle),
        ),
        body: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Texto(texto: espacio.nombre, tipo: TipoTexto.title),
                const SizedBox(height: 8),
                Texto(texto: espacio.ubicacion, tipo: TipoTexto.secondary),
                const SizedBox(height: 4),
                Texto(texto: 'Aforo máximo: ${espacio.aforo}'),
                Texto(
                  texto:
                      '${_precio(espacio.precioHoraCentimos)} ${espacio.moneda} / hora',
                  tipo: TipoTexto.destacado,
                ),
                const SizedBox(height: 24),
                const _TituloFormulario(texto: 'Datos de la reserva'),
                DropdownButtonFormField<String>(
                  initialValue: _actividad,
                  decoration: const InputDecoration(labelText: 'Actividad'),
                  items: espacio.actividades
                      .map(
                        (actividad) => DropdownMenuItem(
                          value: actividad,
                          child: Texto(texto: actividad),
                        ),
                      )
                      .toList(),
                  onChanged: (valor) {
                    if (valor != null) setState(() => _actividad = valor);
                  },
                  validator: (valor) =>
                      valor == null || !espacio.admiteActividad(valor)
                      ? 'Selecciona una actividad válida.'
                      : null,
                ),
                const SizedBox(height: 12),
                FormField<DateTime>(
                  key: _fechaKey,
                  initialValue: _fecha,
                  validator: _validarFecha,
                  builder: (campo) => Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.calendar_today_outlined),
                        title: Text(_fechaTexto(_fecha)),
                        subtitle: const Texto(
                          texto: 'Fecha de la actividad',
                          tipo: TipoTexto.secondary,
                        ),
                        onTap: _seleccionarFecha,
                      ),
                      if (campo.errorText != null)
                        _ErrorCampo(mensaje: campo.errorText!),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: FormField<TimeOfDay>(
                        key: _inicioKey,
                        initialValue: _inicio,
                        validator: _validarInicio,
                        builder: (campo) => Column(
                          children: [
                            _SelectorHora(
                              etiqueta: 'Inicio',
                              hora: _inicio,
                              onTap: () => _seleccionarHora(inicio: true),
                            ),
                            if (campo.errorText != null)
                              _ErrorCampo(mensaje: campo.errorText!),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FormField<TimeOfDay>(
                        key: _finKey,
                        initialValue: _fin,
                        validator: _validarFin,
                        builder: (campo) => Column(
                          children: [
                            _SelectorHora(
                              etiqueta: 'Fin',
                              hora: _fin,
                              onTap: () => _seleccionarHora(inicio: false),
                            ),
                            if (campo.errorText != null)
                              _ErrorCampo(mensaje: campo.errorText!),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _asistentesController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: 'Número de asistentes',
                    helperText: 'Entre 1 y ${espacio.aforo}',
                    border: const OutlineInputBorder(),
                  ),
                  validator: _validarAsistentes,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 24),
                const _TituloFormulario(texto: 'Servicios extra'),
                if (espacio.serviciosDisponibles.isEmpty)
                  const Texto(texto: 'Sin servicios extra disponibles')
                else
                  ...espacio.serviciosDisponibles.map(_servicioSelector),
                const SizedBox(height: 24),
                _ResumenReserva(
                  espacio: espacio,
                  duracionHoras: _duracionHoras,
                  extrasCentimos: _extrasCentimos(espacio),
                  alquilerCentimos: PrecioReserva.alquilerCentimos(
                    espacio.precioHoraCentimos,
                    _duracionHoras,
                  ),
                  totalCentimos: PrecioReserva.totalCentimos(
                    tarifaHoraCentimos: espacio.precioHoraCentimos,
                    duracionHoras: _duracionHoras,
                    extrasCentimos: _extrasCentimos(espacio),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: Boton(
                    texto: 'Continuar a la revisión',
                    onPressed: _continuar,
                  ),
                ),
                TextButton(
                  onPressed: _limpiar,
                  child: const Text('Limpiar formulario'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  int _extrasCentimos(Espacio espacio) =>
      PrecioReserva.extrasCentimos(espacio, _serviciosSeleccionados);

  Widget _servicioSelector(ServicioExtra servicio) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: _serviciosSeleccionados.contains(servicio.id),
      title: Texto(texto: servicio.nombre),
      subtitle: Texto(texto: '${_precio(servicio.precioCentimos)} EUR'),
      onChanged: (seleccionado) {
        setState(() {
          if (seleccionado == true) {
            _serviciosSeleccionados.add(servicio.id);
          } else {
            _serviciosSeleccionados.remove(servicio.id);
          }
        });
      },
    );
  }

  DateTime _combinar(DateTime fecha, TimeOfDay hora) =>
      DateTime(fecha.year, fecha.month, fecha.day, hora.hour, hora.minute);
}

class _TituloFormulario extends StatelessWidget {
  const _TituloFormulario({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Texto(texto: texto, tipo: TipoTexto.subtitle),
    );
  }
}

class _SelectorHora extends StatelessWidget {
  const _SelectorHora({
    required this.etiqueta,
    required this.hora,
    required this.onTap,
  });

  final String etiqueta;
  final TimeOfDay hora;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Texto(texto: etiqueta, tipo: TipoTexto.secondary),
      subtitle: Texto(texto: hora.format(context), tipo: TipoTexto.subtitle),
      leading: const Icon(Icons.schedule_outlined),
      onTap: onTap,
    );
  }
}

class _ErrorCampo extends StatelessWidget {
  const _ErrorCampo({required this.mensaje});

  final String mensaje;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 12, bottom: 8),
        child: Text(
          mensaje,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    );
  }
}

class _ResumenReserva extends StatelessWidget {
  const _ResumenReserva({
    required this.espacio,
    required this.duracionHoras,
    required this.extrasCentimos,
    required this.alquilerCentimos,
    required this.totalCentimos,
  });

  final Espacio espacio;
  final int duracionHoras;
  final int extrasCentimos;
  final int alquilerCentimos;
  final int totalCentimos;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Texto(texto: 'Desglose', tipo: TipoTexto.subtitle),
            const SizedBox(height: 10),
            Texto(texto: 'Duración: $duracionHoras horas'),
            Texto(
              texto:
                  'Tarifa: ${_precio(espacio.precioHoraCentimos)} ${espacio.moneda} / hora',
            ),
            Texto(
              texto: 'Alquiler: ${_precio(alquilerCentimos)} ${espacio.moneda}',
            ),
            Texto(
              texto: 'Extras: ${_precio(extrasCentimos)} ${espacio.moneda}',
            ),
            const Divider(height: 20),
            Texto(
              texto: 'Total: ${_precio(totalCentimos)} ${espacio.moneda}',
              tipo: TipoTexto.subtitle,
            ),
          ],
        ),
      ),
    );
  }
}

String _fechaTexto(DateTime fecha) {
  return '${fecha.day.toString().padLeft(2, '0')}/'
      '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
}

String _precio(int centimos) => (centimos / 100).toStringAsFixed(2);
