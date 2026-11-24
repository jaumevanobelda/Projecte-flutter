import 'package:entrega_1/data/repositories/espacios_repository.dart';
import 'package:entrega_1/data/repositories/reservas_repository.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/data/services/datos_demo.dart';
import 'package:entrega_1/data/services/datos_simulados_service.dart';
import 'package:entrega_1/domain/models/reserva.dart';

class MisReservasViewModel {
  MisReservasViewModel({DatosSimuladosService? service}) {
    final datos = service ?? crearServicioDemo();
    final espacios = EspaciosRepository(service: datos);
    final usuarios = UsuariosRepository(service: datos);
    _reservasRepository = ReservasRepository(
      service: datos,
      espacios: espacios,
      usuarios: usuarios,
    );
  }

  late final ReservasRepository _reservasRepository;

  List<Reserva> obtenerPorUsuario(String usuarioId) {
    return _reservasRepository.obtenerPorUsuario(usuarioId);
  }
}
