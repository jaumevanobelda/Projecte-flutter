import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/comentario.dart';
import 'package:entrega_1/domain/models/disponibilidad_dia.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/reserva.dart';
import 'package:entrega_1/ui/acceso/viewmodels/acceso_view_model.dart';
import 'package:entrega_1/ui/acceso/viewmodels/registro_view_model.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:entrega_1/ui/reservas/viewmodels/nueva_reserva_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/mis_reservas_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/reserva_confirmada_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/revision_reserva_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('los ViewModels de acceso y registro delegan al repositorio', () {
    final aplicacion = AplicacionRepository();
    final acceso = AccesoViewModel(aplicacion.usuarios);
    final usuario = acceso.iniciarSesion(
      nombre: 'Alex Lopez',
      correo: 'alex@example.com',
      contrasena: 'demo1234',
    );

    expect(usuario, isNotNull);
    expect(acceso.error, isNull);
    expect(
      acceso.iniciarSesion(
        nombre: 'No existe',
        correo: 'no@example.com',
        contrasena: 'demo1234',
      ),
      isNull,
    );
    expect(acceso.error, 'Los datos de acceso no son correctos');

    final registro = RegistroViewModel(aplicacion.usuarios);
    expect(registro.validarCorreoDisponible('alex@example.com'), isFalse);
    expect(registro.error, 'Este correo ya está registrado');

    final nuevo = registro.registrar(
      nombre: 'Persona de prueba',
      correo: 'nueva@example.com',
      contrasena: 'clave-prueba',
    );
    expect(nuevo?.correo, 'nueva@example.com');
    expect(registro.error, isNull);
  });

  test('el ViewModel de espacios expone modelos de dominio y sus detalles', () {
    final viewModel = EspaciosViewModel();
    final List<Espacio> espacios = viewModel.espacios;

    expect(espacios, isNotEmpty);

    final espacio = viewModel.obtenerPorId(espacios.first.id);
    expect(espacio, isA<Espacio>());
    expect(viewModel.obtenerComentarios(espacio!.id), isA<List<Comentario>>());
    expect(viewModel.obtenerDisponibilidad(espacio.id), hasLength(7));
    expect(
      viewModel.obtenerDisponibilidad(espacio.id).first,
      isA<DisponibilidadDia>(),
    );
  });

  test('el ViewModel de reservas expone reservas de dominio del usuario', () {
    final viewModel = MisReservasViewModel();
    final List<Reserva> reservas = viewModel.obtenerPorUsuario('u1');

    expect(reservas, isNotEmpty);
    expect(reservas.every((reserva) => reserva.usuario.id == 'u1'), isTrue);
  });

  test('el flujo de reserva usa ViewModels hasta la confirmación', () {
    final aplicacion = AplicacionRepository();
    final seleccion = NuevaReservaViewModel(
      espacios: aplicacion.espacios,
      espacioId: 'e1',
    );

    expect(seleccion.hayCambios, isFalse);
    expect(seleccion.validarAsistentes('21'), isNotNull);
    seleccion.cambiarAsistentes('2');
    final borrador = seleccion.crearBorrador();
    expect(borrador, isNotNull);
    expect(seleccion.hayCambios, isTrue);

    final revision = RevisionReservaViewModel(
      aplicacion: aplicacion,
      espacioId: 'e1',
      usuarioId: 'u1',
      borrador: borrador,
    );
    final reserva = revision.confirmar();
    expect(reserva, isNotNull);
    expect(revision.error, isNull);

    final confirmacion = ReservaConfirmadaViewModel(
      aplicacion: aplicacion,
      reservaId: reserva!.id,
      usuarioId: 'u1',
    );
    expect(confirmacion.reserva, same(reserva));
    expect(
      ReservaConfirmadaViewModel(
        aplicacion: aplicacion,
        reservaId: reserva.id,
        usuarioId: 'otro-usuario',
      ).reserva,
      isNull,
    );

    seleccion.dispose();
    revision.dispose();
  });

  test('el desglose solo está disponible para horarios válidos', () {
    final futura = DateTime.now().add(const Duration(days: 2));
    final fecha = DateTime(futura.year, futura.month, futura.day);
    final inicio = DateTime(fecha.year, fecha.month, fecha.day, 10);
    expect(
      ReservaBorrador.esHorarioValido(
        inicio,
        DateTime(fecha.year, fecha.month, fecha.day, 12),
      ),
      isTrue,
    );
    expect(
      ReservaBorrador.esHorarioValido(
        DateTime(fecha.year, fecha.month, fecha.day, 12),
        inicio,
      ),
      isFalse,
    );
    expect(
      ReservaBorrador.esHorarioValido(
        DateTime(2000, fecha.month, fecha.day, 10),
        DateTime(2000, fecha.month, fecha.day, 12),
      ),
      isFalse,
    );
  });
}
