import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/reserva.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ReservaConfirmadaScreen extends StatelessWidget {
  const ReservaConfirmadaScreen({
    super.key,
    required this.reservaId,
    required this.usuarioId,
    required this.aplicacion,
  });

  final String reservaId;
  final String usuarioId;
  final AplicacionRepository aplicacion;

  @override
  Widget build(BuildContext context) {
    final reserva = aplicacion.reservas.obtenerPorId(reservaId);
    if (reserva == null || reserva.usuario.id != usuarioId) {
      return Scaffold(
        appBar: AppBar(title: const Texto(texto: 'Reserva')),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Texto(texto: 'No se encontró la reserva.'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Texto(texto: 'Confirmación', tipo: TipoTexto.subtitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 72,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          const Center(
            child: Texto(texto: 'Reserva confirmada', tipo: TipoTexto.title),
          ),
          const SizedBox(height: 8),
          const Center(
            child: Texto(
              texto: 'La solicitud se ha guardado en memoria.',
              tipo: TipoTexto.secondary,
            ),
          ),
          const SizedBox(height: 28),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Texto(
                    texto: reserva.espacio.nombre,
                    tipo: TipoTexto.subtitle,
                  ),
                  const SizedBox(height: 12),
                  _DatoReserva(etiqueta: 'Actividad', valor: reserva.actividad),
                  _DatoReserva(
                    etiqueta: 'Fecha',
                    valor: _fechaTexto(reserva.inicio),
                  ),
                  _DatoReserva(
                    etiqueta: 'Horario',
                    valor:
                        '${_horaTexto(reserva.inicio)}–${_horaTexto(reserva.fin)}',
                  ),
                  _DatoReserva(
                    etiqueta: 'Asistentes',
                    valor: '${reserva.asistentes}',
                  ),
                  _DatoReserva(
                    etiqueta: 'Total',
                    valor:
                        '${(reserva.precioTotalCentimos / 100).toStringAsFixed(2)} '
                        '${reserva.moneda}',
                  ),
                  _DatoReserva(
                    etiqueta: 'Estado',
                    valor: _estadoTexto(reserva.estado),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Boton(
            texto: 'Ver mis reservas',
            onPressed: () => context.go('/reservas'),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.go('/espacios'),
            child: const Text('Volver a espacios'),
          ),
        ],
      ),
    );
  }
}

class _DatoReserva extends StatelessWidget {
  const _DatoReserva({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Texto(texto: etiqueta, tipo: TipoTexto.secondary),
          ),
          Text(valor),
        ],
      ),
    );
  }
}

String _fechaTexto(DateTime fecha) =>
    '${fecha.day.toString().padLeft(2, '0')}/'
    '${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';

String _horaTexto(DateTime fecha) =>
    '${fecha.hour.toString().padLeft(2, '0')}:00';

String _estadoTexto(EstadoReserva estado) => switch (estado) {
  EstadoReserva.confirmada => 'Confirmada',
  EstadoReserva.pendiente => 'Pendiente',
  EstadoReserva.cancelada => 'Cancelada',
};
