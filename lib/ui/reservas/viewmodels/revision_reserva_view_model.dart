import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/reserva.dart';
import 'package:entrega_1/domain/models/servicio_extra.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:flutter/foundation.dart';

class RevisionReservaViewModel extends ChangeNotifier {
  RevisionReservaViewModel({
    required AplicacionRepository aplicacion,
    required this.espacioId,
    required this.usuarioId,
    required this.borrador,
  }) : _aplicacion = aplicacion,
       espacio = aplicacion.espacios.obtenerPorId(espacioId);

  final AplicacionRepository _aplicacion;
  final String espacioId;
  final String usuarioId;
  final ReservaBorrador? borrador;
  final Espacio? espacio;
  bool _confirmando = false;
  String? _error;

  bool get confirmando => _confirmando;
  String? get error => _error;
  bool get desgloseDisponible => borrador?.horarioValido ?? false;

  List<ServicioExtra> get serviciosSeleccionados {
    final actual = espacio;
    final actualBorrador = borrador;
    if (actual == null || actualBorrador == null) return const [];
    return actual.serviciosDisponibles
        .where((servicio) => actualBorrador.servicioIds.contains(servicio.id))
        .toList();
  }

  Reserva? confirmar() {
    final actualBorrador = borrador;
    if (_confirmando || actualBorrador == null || espacio == null) return null;
    if (!actualBorrador.horarioValido) {
      _error = 'El horario de la reserva no es válido.';
      notifyListeners();
      return null;
    }

    _confirmando = true;
    _error = null;
    notifyListeners();
    try {
      return _aplicacion.reservas.crear(
        solicitudId: actualBorrador.id,
        espacioId: espacioId,
        usuarioId: usuarioId,
        actividad: actualBorrador.actividad,
        inicio: actualBorrador.inicio,
        fin: actualBorrador.fin,
        asistentes: actualBorrador.asistentes,
        servicioIds: actualBorrador.servicioIds,
      );
    } on ArgumentError catch (error) {
      _error = error.message.toString();
      return null;
    } on StateError catch (error) {
      _error = error.message;
      return null;
    } finally {
      _confirmando = false;
      notifyListeners();
    }
  }
}
