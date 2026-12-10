import '../../domain/models/reserva.dart';
import '../../domain/models/precio_reserva.dart';
import '../../domain/models/servicio_contratado.dart';
import '../../domain/models/servicio_extra.dart';
import '../models/reserva_dto.dart';
import '../services/datos_simulados_service.dart';
import 'espacios_repository.dart';
import 'usuarios_repository.dart';

import 'package:flutter/foundation.dart';

class ReservasRepository extends ChangeNotifier {
  ReservasRepository({
    required DatosSimuladosService service,
    required EspaciosRepository espacios,
    required UsuariosRepository usuarios,
  }) : _reservas = _convertirTodos(
         service.leerReservas(),
         espacios: espacios,
         usuarios: usuarios,
       ),
       _espaciosRepository = espacios,
       _usuariosRepository = usuarios;

  final List<Reserva> _reservas;

  List<Reserva> obtenerPorUsuario(String usuarioId) {
    return List.unmodifiable(
      _reservas.where((reserva) => reserva.usuario.id == usuarioId),
    );
  }

  Reserva? obtenerPorId(String id) {
    for (final reserva in _reservas) {
      if (reserva.id == id) return reserva;
    }
    return null;
  }

  Reserva crear({
    required String solicitudId,
    required String espacioId,
    required String usuarioId,
    required String actividad,
    required DateTime inicio,
    required DateTime fin,
    required int asistentes,
    required List<String> servicioIds,
  }) {
    final reservaExistente = _reservasPorSolicitud[solicitudId];
    if (reservaExistente != null) return reservaExistente;

    final espacio = _espaciosRepository.obtenerPorId(espacioId);
    final usuario = _usuariosRepository.obtenerPorId(usuarioId);
    if (espacio == null || usuario == null) {
      throw StateError('No se pudo asociar la reserva al espacio o usuario.');
    }
    if (!espacio.admiteActividad(actividad) ||
        asistentes < 1 ||
        asistentes > espacio.aforo ||
        !fin.isAfter(inicio) ||
        inicio.minute != 0 ||
        fin.minute != 0 ||
        inicio.second != 0 ||
        fin.second != 0 ||
        inicio.millisecond != 0 ||
        fin.millisecond != 0 ||
        inicio.microsecond != 0 ||
        fin.microsecond != 0 ||
        !inicio.isAfter(DateTime.now()) ||
        inicio.year != fin.year ||
        inicio.month != fin.month ||
        inicio.day != fin.day) {
      throw ArgumentError('Los datos de la reserva no son válidos.');
    }

    final servicios = <ServicioContratado>[];
    final idsUnicos = <String>{};
    for (final servicioId in servicioIds) {
      if (!idsUnicos.add(servicioId)) {
        throw ArgumentError('No se puede repetir un servicio extra.');
      }
      final serviciosCoincidentes = espacio.serviciosDisponibles.where(
        (item) => item.id == servicioId,
      );
      final servicio = serviciosCoincidentes.isEmpty
          ? null
          : serviciosCoincidentes.first;
      if (servicio == null) {
        throw ArgumentError(
          'El servicio seleccionado no pertenece al espacio.',
        );
      }
      servicios.add(
        ServicioContratado(
          servicioId: servicio.id,
          nombre: servicio.nombre,
          precioCentimos: servicio.precioCentimos,
        ),
      );
    }

    final duracion = fin.difference(inicio).inHours;
    if (duracion < 1 || fin.difference(inicio).inMinutes != duracion * 60) {
      throw ArgumentError('La reserva debe durar horas completas.');
    }

    var siguienteId = _reservas.length + 1;
    var id = 'r$siguienteId';
    while (obtenerPorId(id) != null) {
      siguienteId++;
      id = 'r$siguienteId';
    }
    final reserva = Reserva(
      id: id,
      espacio: espacio,
      usuario: usuario,
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      estado: EstadoReserva.confirmada,
      serviciosContratados: List.unmodifiable(servicios),
      tarifaHoraCentimos: espacio.precioHoraCentimos,
      precioTotalCentimos: PrecioReserva.totalCentimos(
        tarifaHoraCentimos: espacio.precioHoraCentimos,
        duracionHoras: duracion,
        extrasCentimos: PrecioReserva.extrasCentimos(espacio, servicioIds),
      ),
      moneda: espacio.moneda,
    );
    _reservas.add(reserva);
    _reservasPorSolicitud[solicitudId] = reserva;
    notifyListeners();
    return reserva;
  }

  final Map<String, Reserva> _reservasPorSolicitud = {};
  final EspaciosRepository _espaciosRepository;
  final UsuariosRepository _usuariosRepository;

  static List<Reserva> _convertirTodos(
    List<ReservaDto> dtos, {
    required EspaciosRepository espacios,
    required UsuariosRepository usuarios,
  }) {
    final ids = <String>{};
    final reservas = <Reserva>[];
    for (final dto in dtos) {
      if (!ids.add(dto.id)) {
        throw StateError('Identificador duplicado en reservas: ${dto.id}');
      }
      reservas.add(_convertir(dto, espacios: espacios, usuarios: usuarios));
    }
    return reservas;
  }

  static Reserva _convertir(
    ReservaDto dto, {
    required EspaciosRepository espacios,
    required UsuariosRepository usuarios,
  }) {
    final espacio = espacios.obtenerPorId(dto.espacioId);
    final usuario = usuarios.obtenerPorId(dto.usuarioId);
    if (espacio == null || usuario == null) {
      throw StateError('Referencia de reserva inexistente: ${dto.id}');
    }

    final inicio = DateTime.parse(dto.inicioIso);
    final fin = DateTime.parse(dto.finIso);
    if (!fin.isAfter(inicio)) {
      throw StateError('Intervalo de reserva no válido: ${dto.id}');
    }
    final duracion = fin.difference(inicio);
    if (duracion.inMinutes % 60 != 0 || duracion.inHours <= 0) {
      throw StateError('La reserva debe durar horas completas: ${dto.id}');
    }
    if (dto.asistentes <= 0 || dto.asistentes > espacio.aforo) {
      throw StateError('Aforo inválido en la reserva ${dto.id}');
    }
    if (!espacio.admiteActividad(dto.actividad)) {
      throw StateError('Actividad no admitida en la reserva ${dto.id}');
    }
    if (dto.tarifaHoraCentimos < 0 ||
        dto.precioTotalCentimos < 0 ||
        dto.moneda != espacio.moneda) {
      throw StateError('Importe o moneda inválidos en la reserva ${dto.id}');
    }

    final servicioIds = <String>{};
    var totalServicios = 0;
    final servicios = <ServicioContratado>[];
    for (final servicioDto in dto.serviciosContratados) {
      if (!servicioIds.add(servicioDto.servicioId) ||
          servicioDto.precioCentimos < 0) {
        throw StateError('Servicios inválidos en la reserva ${dto.id}');
      }
      ServicioExtra? servicio;
      for (final extra in espacio.serviciosDisponibles) {
        if (extra.id == servicioDto.servicioId) {
          servicio = extra;
          break;
        }
      }
      if (servicio == null) {
        throw StateError('Servicio inexistente en la reserva ${dto.id}');
      }
      totalServicios += servicioDto.precioCentimos;
      servicios.add(
        ServicioContratado(
          servicioId: servicioDto.servicioId,
          nombre: servicioDto.nombre,
          precioCentimos: servicioDto.precioCentimos,
        ),
      );
    }
    final totalEsperado =
        dto.tarifaHoraCentimos * duracion.inHours + totalServicios;
    if (dto.precioTotalCentimos != totalEsperado) {
      throw StateError('Total inválido en la reserva ${dto.id}');
    }

    final estado = switch (dto.codigoEstado) {
      'CONF' => EstadoReserva.confirmada,
      'PEND' => EstadoReserva.pendiente,
      'CANC' => EstadoReserva.cancelada,
      _ => throw FormatException('Estado de reserva desconocido'),
    };

    return Reserva(
      id: dto.id,
      espacio: espacio,
      usuario: usuario,
      actividad: dto.actividad,
      inicio: inicio,
      fin: fin,
      asistentes: dto.asistentes,
      estado: estado,
      serviciosContratados: List.unmodifiable(servicios),
      tarifaHoraCentimos: dto.tarifaHoraCentimos,
      precioTotalCentimos: dto.precioTotalCentimos,
      moneda: dto.moneda,
    );
  }
}
