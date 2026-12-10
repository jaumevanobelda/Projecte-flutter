import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/precio_reserva.dart';

class ReservaBorrador {
  ReservaBorrador({
    required this.id,
    required this.espacioId,
    required this.actividad,
    required this.inicio,
    required this.fin,
    required this.asistentes,
    required List<String> servicioIds,
  }) : servicioIds = List.unmodifiable(servicioIds);

  factory ReservaBorrador.crear({
    required String espacioId,
    required String actividad,
    required DateTime inicio,
    required DateTime fin,
    required int asistentes,
    required List<String> servicioIds,
  }) {
    return ReservaBorrador(
      id: 'solicitud-${DateTime.now().microsecondsSinceEpoch}',
      espacioId: espacioId,
      actividad: actividad,
      inicio: inicio,
      fin: fin,
      asistentes: asistentes,
      servicioIds: servicioIds,
    );
  }

  final String id;
  final String espacioId;
  final String actividad;
  final DateTime inicio;
  final DateTime fin;
  final int asistentes;
  final List<String> servicioIds;

  bool get horarioValido => esHorarioValido(inicio, fin);

  static bool esHorarioValido(DateTime inicio, DateTime fin) {
    final duracion = fin.difference(inicio);
    return inicio.isAfter(DateTime.now()) &&
        fin.isAfter(inicio) &&
        inicio.minute == 0 &&
        fin.minute == 0 &&
        inicio.second == 0 &&
        fin.second == 0 &&
        inicio.millisecond == 0 &&
        fin.millisecond == 0 &&
        inicio.microsecond == 0 &&
        fin.microsecond == 0 &&
        inicio.year == fin.year &&
        inicio.month == fin.month &&
        inicio.day == fin.day &&
        duracion.inHours >= 1 &&
        duracion.inMinutes == duracion.inHours * 60;
  }

  int get duracionHoras => fin.difference(inicio).inHours;

  int extrasCentimos(Espacio espacio) =>
      PrecioReserva.extrasCentimos(espacio, servicioIds);

  int alquilerCentimos(Espacio espacio) =>
      PrecioReserva.alquilerCentimos(espacio.precioHoraCentimos, duracionHoras);

  int totalCentimos(Espacio espacio) => PrecioReserva.totalCentimos(
    tarifaHoraCentimos: espacio.precioHoraCentimos,
    duracionHoras: duracionHoras,
    extrasCentimos: extrasCentimos(espacio),
  );
}
