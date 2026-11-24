import 'package:entrega_1/data/repositories/comentarios_repository.dart';
import 'package:entrega_1/data/repositories/disponibilidad_repository.dart';
import 'package:entrega_1/data/repositories/espacios_repository.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/data/services/datos_demo.dart';
import 'package:entrega_1/data/services/datos_simulados_service.dart';
import 'package:entrega_1/domain/models/comentario.dart';
import 'package:entrega_1/domain/models/disponibilidad_dia.dart';
import 'package:entrega_1/domain/models/espacio.dart';

class EspaciosViewModel {
  EspaciosViewModel({DatosSimuladosService? service}) {
    final datos = service ?? crearServicioDemo();
    _espaciosRepository = EspaciosRepository(service: datos);
    final usuarios = UsuariosRepository(service: datos);
    _comentariosRepository = ComentariosRepository(
      service: datos,
      usuarios: usuarios,
      espacios: _espaciosRepository,
    );
    _disponibilidadRepository = DisponibilidadRepository(
      service: datos,
      espacios: _espaciosRepository,
    );
  }

  late final EspaciosRepository _espaciosRepository;
  late final ComentariosRepository _comentariosRepository;
  late final DisponibilidadRepository _disponibilidadRepository;

  List<Espacio> get espacios => _espaciosRepository.obtenerTodos();

  Espacio? obtenerPorId(String id) => _espaciosRepository.obtenerPorId(id);

  List<Comentario> obtenerComentarios(String espacioId) {
    return _comentariosRepository.obtenerPorEspacio(espacioId);
  }

  List<DisponibilidadDia> obtenerDisponibilidad(String espacioId) {
    return _disponibilidadRepository.obtenerSieteDias(
      espacioId,
      fechaReferenciaDemo,
    );
  }
}
