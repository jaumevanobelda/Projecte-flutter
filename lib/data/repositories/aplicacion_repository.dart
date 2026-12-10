import 'package:entrega_1/data/repositories/espacios_repository.dart';
import 'package:entrega_1/data/repositories/reservas_repository.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/data/services/datos_demo.dart';
import 'package:entrega_1/data/services/datos_simulados_service.dart';

class AplicacionRepository {
  factory AplicacionRepository({DatosSimuladosService? service}) {
    final datos = service ?? crearServicioDemo();
    final espacios = EspaciosRepository(service: datos);
    final usuarios = UsuariosRepository(service: datos);
    final reservas = ReservasRepository(
      service: datos,
      espacios: espacios,
      usuarios: usuarios,
    );
    return AplicacionRepository._(
      service: datos,
      espacios: espacios,
      usuarios: usuarios,
      reservas: reservas,
    );
  }

  AplicacionRepository._({
    required this.service,
    required this.espacios,
    required this.usuarios,
    required this.reservas,
  });

  final DatosSimuladosService service;
  final EspaciosRepository espacios;
  final UsuariosRepository usuarios;
  final ReservasRepository reservas;
}
