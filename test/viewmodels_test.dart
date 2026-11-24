import 'package:entrega_1/domain/models/comentario.dart';
import 'package:entrega_1/domain/models/disponibilidad_dia.dart';
import 'package:entrega_1/domain/models/espacio.dart';
import 'package:entrega_1/domain/models/reserva.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/mis_reservas_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
}
