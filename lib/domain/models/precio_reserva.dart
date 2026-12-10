import 'espacio.dart';

class PrecioReserva {
  const PrecioReserva._();

  static int alquilerCentimos(int tarifaHoraCentimos, int duracionHoras) =>
      tarifaHoraCentimos * duracionHoras;

  static int extrasCentimos(Espacio espacio, Iterable<String> servicioIds) {
    final ids = servicioIds.toSet();
    return espacio.serviciosDisponibles
        .where((servicio) => ids.contains(servicio.id))
        .fold(0, (total, servicio) => total + servicio.precioCentimos);
  }

  static int totalCentimos({
    required int tarifaHoraCentimos,
    required int duracionHoras,
    required int extrasCentimos,
  }) => alquilerCentimos(tarifaHoraCentimos, duracionHoras) + extrasCentimos;
}
