import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/reserva.dart';

class ReservaConfirmadaViewModel {
  ReservaConfirmadaViewModel({
    required AplicacionRepository aplicacion,
    required String reservaId,
    required String usuarioId,
  }) : reserva = _obtenerReserva(aplicacion, reservaId, usuarioId);

  static Reserva? _obtenerReserva(
    AplicacionRepository aplicacion,
    String reservaId,
    String usuarioId,
  ) {
    final reserva = aplicacion.reservas.obtenerPorId(reservaId);
    return reserva?.usuario.id == usuarioId ? reserva : null;
  }

  final Reserva? reserva;
}
