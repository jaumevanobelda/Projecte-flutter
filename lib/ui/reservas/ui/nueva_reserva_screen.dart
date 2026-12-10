import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/servicio_extra.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/dialogo_confirmacion.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:entrega_1/ui/reservas/viewmodels/nueva_reserva_view_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NuevaReservaScreen extends StatefulWidget {
  const NuevaReservaScreen({
    super.key,
    required this.espacioId,
    this.borrador,
    this.viewModel,
  });

  final String espacioId;
  final ReservaBorrador? borrador;
  final NuevaReservaViewModel? viewModel;

  @override
  State<NuevaReservaScreen> createState() => _NuevaReservaScreenState();
}

class _NuevaReservaScreenState extends State<NuevaReservaScreen> {
  late final NuevaReservaViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  final _fechaKey = GlobalKey<FormFieldState<DateTime>>();
  final _inicioKey = GlobalKey<FormFieldState<TimeOfDay>>();
  final _finKey = GlobalKey<FormFieldState<TimeOfDay>>();
  late final TextEditingController _asistentesController;
  var _redireccionandoTrasPop = false;

  @override
  void initState() {
    super.initState();
    _viewModel =
        widget.viewModel ??
        NuevaReservaViewModel(
          espacios: AplicacionRepository().espacios,
          espacioId: widget.espacioId,
          borrador: widget.borrador,
        );
    _viewModel.addListener(_actualizar);
    _asistentesController = TextEditingController(text: _viewModel.asistentes);
  }

  Espacio? get _espacio => _viewModel.espacio;
  String? get _actividad => _viewModel.actividad;
  DateTime get _fecha => _viewModel.fecha;
  TimeOfDay get _inicio => _viewModel.inicio;
  TimeOfDay get _fin => _viewModel.fin;
  Set<String> get _serviciosSeleccionados => _viewModel.serviciosSeleccionados;
  int get _duracionHoras => _viewModel.duracionHoras;
  bool get _hayCambios => _viewModel.hayCambios;

  void _actualizar() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_actualizar)
      ..dispose();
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
      _viewModel.cambiarFecha(fecha);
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
    if (inicio) {
      _viewModel.cambiarInicio(hora);
    } else {
      _viewModel.cambiarFin(hora);
    }
    (inicio ? _inicioKey : _finKey).currentState?.didChange(hora);
    _finKey.currentState?.validate();
  }

  String? _validarInicio(TimeOfDay? hora) => _viewModel.validarInicio(hora);

  String? _validarFin(TimeOfDay? hora) => _viewModel.validarFin(hora);

  String? _validarFecha(DateTime? fecha) => _viewModel.validarFecha(fecha);

  String? _validarAsistentes(String? valor) =>
      _viewModel.validarAsistentes(valor);

  Future<bool> _confirmarDescarte() async {
    if (!_hayCambios) return true;
    return mostrarDialogoConfirmacion(
      context,
      titulo: 'Descartar cambios',
      mensaje: 'Los datos introducidos se perderán. ¿Quieres continuar?',
      textoConfirmar: 'Descartar',
    );
  }

  Future<void> _volverAlDetalle() async {
    if (await _confirmarDescarte() && mounted) {
      context.go('/espacios/${widget.espacioId}');
    }
  }

  Future<void> _limpiar() async {
    final confirmar = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Limpiar formulario',
      mensaje: 'Se restablecerán los datos de la reserva. ¿Quieres continuar?',
      textoConfirmar: 'Limpiar',
    );
    if (!confirmar || !mounted) return;
    _viewModel.limpiar();
    _asistentesController.text = _viewModel.asistentes;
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
    final borrador = _viewModel.crearBorrador();
    if (borrador == null) return;
    context.go('/reserva/${widget.espacioId}/revision', extra: borrador);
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
                  onChanged: _viewModel.cambiarActividad,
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
                  onChanged: _viewModel.cambiarAsistentes,
                ),
                const SizedBox(height: 24),
                const _TituloFormulario(texto: 'Servicios extra'),
                if (espacio.serviciosDisponibles.isEmpty)
                  const Texto(texto: 'Sin servicios extra disponibles')
                else
                  ...espacio.serviciosDisponibles.map(_servicioSelector),
                const SizedBox(height: 24),
                if (_viewModel.desgloseDisponible)
                  _ResumenReserva(
                    espacio: espacio,
                    duracionHoras: _duracionHoras,
                    extrasCentimos: _viewModel.extrasCentimos,
                    alquilerCentimos: _viewModel.alquilerCentimos,
                    totalCentimos: _viewModel.totalCentimos,
                  )
                else
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Texto(
                        texto:
                            'Completa un horario válido para ver el desglose.',
                      ),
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

  Widget _servicioSelector(ServicioExtra servicio) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: _serviciosSeleccionados.contains(servicio.id),
      title: Texto(texto: servicio.nombre),
      subtitle: Texto(texto: '${_precio(servicio.precioCentimos)} EUR'),
      onChanged: (seleccionado) =>
          _viewModel.alternarServicio(servicio.id, seleccionado ?? false),
    );
  }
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
