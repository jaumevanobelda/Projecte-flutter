import 'package:entrega_1/data/repositories/espacios_repository.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/precio_reserva.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:flutter/material.dart';

class NuevaReservaViewModel extends ChangeNotifier {
  NuevaReservaViewModel({
    required EspaciosRepository espacios,
    required String espacioId,
    ReservaBorrador? borrador,
  }) : _espacio = espacios.obtenerPorId(espacioId),
       _borradorOriginal = borrador {
    if (borrador != null) {
      _actividad = borrador.actividad;
      _fecha = DateUtils.dateOnly(borrador.inicio);
      _inicio = TimeOfDay.fromDateTime(borrador.inicio);
      _fin = TimeOfDay.fromDateTime(borrador.fin);
      _asistentes = '${borrador.asistentes}';
      _serviciosSeleccionados.addAll(borrador.servicioIds);
    } else {
      final espacio = _espacio;
      _actividad = espacio == null || espacio.actividades.isEmpty
          ? null
          : espacio.actividades.first;
      final siguienteDia = DateTime.now().add(const Duration(days: 1));
      _fecha = DateUtils.dateOnly(siguienteDia);
      _inicio = const TimeOfDay(hour: 10, minute: 0);
      _fin = const TimeOfDay(hour: 12, minute: 0);
      _asistentes = '1';
    }

    _fechaInicial = _fecha;
    _actividadInicial = _actividad;
    _inicioInicial = _inicio;
    _finInicial = _fin;
    _asistentesIniciales = _asistentes;
    _serviciosIniciales = Set.of(_serviciosSeleccionados);
  }

  final Espacio? _espacio;
  final ReservaBorrador? _borradorOriginal;
  final Set<String> _serviciosSeleccionados = {};
  late String? _actividad;
  late DateTime _fecha;
  late TimeOfDay _inicio;
  late TimeOfDay _fin;
  late String _asistentes;
  late final DateTime _fechaInicial;
  late final String? _actividadInicial;
  late final TimeOfDay _inicioInicial;
  late final TimeOfDay _finInicial;
  late final String _asistentesIniciales;
  late final Set<String> _serviciosIniciales;

  Espacio? get espacio => _espacio;
  String? get actividad => _actividad;
  DateTime get fecha => _fecha;
  TimeOfDay get inicio => _inicio;
  TimeOfDay get fin => _fin;
  String get asistentes => _asistentes;
  Set<String> get serviciosSeleccionados =>
      Set.unmodifiable(_serviciosSeleccionados);

  DateTime get inicioDateTime => _combinar(_fecha, _inicio);
  DateTime get finDateTime => _combinar(_fecha, _fin);
  int get duracionHoras => finDateTime.difference(inicioDateTime).inHours;
  bool get desgloseDisponible =>
      ReservaBorrador.esHorarioValido(inicioDateTime, finDateTime);

  bool get hayCambios =>
      _fecha != _fechaInicial ||
      _actividad != _actividadInicial ||
      _inicio != _inicioInicial ||
      _fin != _finInicial ||
      _asistentes != _asistentesIniciales ||
      _serviciosSeleccionados.length != _serviciosIniciales.length ||
      !_serviciosSeleccionados.containsAll(_serviciosIniciales);

  int get extrasCentimos =>
      PrecioReserva.extrasCentimos(_espacio!, _serviciosSeleccionados);
  int get alquilerCentimos => PrecioReserva.alquilerCentimos(
    _espacio!.precioHoraCentimos,
    duracionHoras,
  );
  int get totalCentimos => PrecioReserva.totalCentimos(
    tarifaHoraCentimos: _espacio!.precioHoraCentimos,
    duracionHoras: duracionHoras,
    extrasCentimos: extrasCentimos,
  );

  void cambiarActividad(String? actividad) {
    _actividad = actividad;
    notifyListeners();
  }

  void cambiarFecha(DateTime fecha) {
    _fecha = DateUtils.dateOnly(fecha);
    notifyListeners();
  }

  void cambiarInicio(TimeOfDay hora) {
    _inicio = hora;
    notifyListeners();
  }

  void cambiarFin(TimeOfDay hora) {
    _fin = hora;
    notifyListeners();
  }

  void cambiarAsistentes(String asistentes) {
    _asistentes = asistentes;
    notifyListeners();
  }

  void alternarServicio(String servicioId, bool seleccionado) {
    if (seleccionado) {
      _serviciosSeleccionados.add(servicioId);
    } else {
      _serviciosSeleccionados.remove(servicioId);
    }
    notifyListeners();
  }

  String? validarInicio(TimeOfDay? hora) {
    if (hora == null) return 'Selecciona la hora de inicio.';
    if (hora.minute != 0) return 'La hora de inicio debe estar en punto.';
    if (!inicioDateTime.isAfter(DateTime.now())) {
      return 'La fecha y hora de inicio deben ser futuras.';
    }
    return null;
  }

  String? validarFin(TimeOfDay? hora) {
    if (hora == null) return 'Selecciona la hora de fin.';
    if (hora.minute != 0) return 'La hora de fin debe estar en punto.';
    if (!hora.isAfter(_inicio)) {
      return 'La hora de fin debe ser posterior al inicio.';
    }
    if (finDateTime.difference(inicioDateTime).inMinutes < 60) {
      return 'La duración mínima es de una hora.';
    }
    return null;
  }

  String? validarFecha(DateTime? fecha) {
    if (fecha == null) return 'Selecciona una fecha.';
    if (DateUtils.dateOnly(fecha)
        .isBefore(DateUtils.dateOnly(DateTime.now()))) {
      return 'La fecha no puede estar en el pasado.';
    }
    return null;
  }

  String? validarAsistentes(String? valor) {
    final cantidad = int.tryParse(valor?.trim() ?? '');
    if (cantidad == null) {
      return 'Introduce un número entero de asistentes.';
    }
    final aforo = _espacio?.aforo ?? 0;
    if (cantidad < 1 || cantidad > aforo) {
      return 'El número debe estar entre 1 y $aforo.';
    }
    return null;
  }

  void limpiar() {
    final espacio = _espacio;
    _actividad = espacio == null || espacio.actividades.isEmpty
        ? null
        : espacio.actividades.first;
    final siguienteDia = DateTime.now().add(const Duration(days: 1));
    _fecha = DateUtils.dateOnly(siguienteDia);
    _inicio = const TimeOfDay(hour: 10, minute: 0);
    _fin = const TimeOfDay(hour: 12, minute: 0);
    _asistentes = '1';
    _serviciosSeleccionados.clear();
    notifyListeners();
  }

  ReservaBorrador? crearBorrador() {
    final espacio = _espacio;
    final actividad = _actividad;
    final cantidad = int.tryParse(_asistentes.trim());
    if (espacio == null || actividad == null || cantidad == null) return null;

    return ReservaBorrador(
      id:
          _borradorOriginal?.id ??
          'solicitud-${DateTime.now().microsecondsSinceEpoch}',
      espacioId: espacio.id,
      actividad: actividad,
      inicio: inicioDateTime,
      fin: finDateTime,
      asistentes: cantidad,
      servicioIds: _serviciosSeleccionados.toList(),
    );
  }

  static DateTime _combinar(DateTime fecha, TimeOfDay hora) =>
      DateTime(fecha.year, fecha.month, fecha.day, hora.hour, hora.minute);
}
