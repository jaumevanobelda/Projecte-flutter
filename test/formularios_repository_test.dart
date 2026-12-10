import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el registro normaliza el correo y permite autenticar al usuario', () {
    final aplicacion = AplicacionRepository();
    final usuario = aplicacion.usuarios.registrar(
      nombre: '  Taylor Demo  ',
      correo: '  Taylor@Example.com ',
      contrasena: 'clave-segura',
    );

    expect(usuario.nombre, 'Taylor Demo');
    expect(usuario.correo, 'taylor@example.com');
    expect(
      aplicacion.usuarios.autenticar(
        nombre: 'Taylor Demo',
        correo: 'TAYLOR@EXAMPLE.COM',
        contrasena: 'clave-segura',
      ),
      same(usuario),
    );
    expect(
      aplicacion.usuarios.autenticar(
        nombre: 'Taylor Demo',
        correo: 'TAYLOR@EXAMPLE.COM',
        contrasena: 'incorrecta',
      ),
      isNull,
    );
    expect(
      () => aplicacion.usuarios.registrar(
        nombre: 'Otro nombre',
        correo: 'TAYLOR@example.com',
        contrasena: 'otra-clave',
      ),
      throwsStateError,
    );
  });

  test('crear una reserva calcula el total y evita duplicados', () {
    final aplicacion = AplicacionRepository();
    final fecha = DateTime.now().add(const Duration(days: 2));
    final inicio = DateTime(fecha.year, fecha.month, fecha.day, 10);
    final fin = DateTime(fecha.year, fecha.month, fecha.day, 12);

    final reserva = aplicacion.reservas.crear(
      solicitudId: 'solicitud-test',
      espacioId: 'e1',
      usuarioId: 'u1',
      actividad: 'Reunion',
      inicio: inicio,
      fin: fin,
      asistentes: 2,
      servicioIds: ['e1_cafe'],
    );
    final duplicada = aplicacion.reservas.crear(
      solicitudId: 'solicitud-test',
      espacioId: 'e1',
      usuarioId: 'u1',
      actividad: 'Reunion',
      inicio: inicio,
      fin: fin,
      asistentes: 2,
      servicioIds: ['e1_cafe'],
    );

    expect(reserva, same(duplicada));
    expect(reserva.precioTotalCentimos, 7200);
    expect(
      aplicacion.reservas
          .obtenerPorUsuario('u1')
          .where((elemento) => elemento.id == reserva.id),
      hasLength(1),
    );
  });
}
