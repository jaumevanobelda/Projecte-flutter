import 'package:entrega_1/data/repositories/espacios_repository.dart';
import 'package:entrega_1/data/repositories/reservas_repository.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/data/services/datos_demo.dart';
import 'package:entrega_1/data/services/datos_simulados_service.dart';
import 'package:entrega_1/domain/models/reserva.dart';
import 'package:flutter/foundation.dart';

class MisReservasViewModel extends ChangeNotifier {
  MisReservasViewModel({
    DatosSimuladosService? service,
    ReservasRepository? repository,
  }) {
    if (repository != null) {
      _reservasRepository = repository;
    } else {
      final datos = service ?? crearServicioDemo();
      final espacios = EspaciosRepository(service: datos);
      final usuarios = UsuariosRepository(service: datos);
      _reservasRepository = ReservasRepository(
        service: datos,
        espacios: espacios,
        usuarios: usuarios,
      );
    }
    _reservasRepository.addListener(notifyListeners);
  }

  late final ReservasRepository _reservasRepository;

  @override
  void dispose() {
    _reservasRepository.removeListener(notifyListeners);
    super.dispose();
  }

  List<Reserva> obtenerPorUsuario(String usuarioId) {
    return _reservasRepository.obtenerPorUsuario(usuarioId);
  }
}
