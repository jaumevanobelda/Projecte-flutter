import 'package:entrega_1/domain/models/reserva.dart';
import 'package:entrega_1/ui/core/ui/reserva_tarjeta.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/ui/reservas/viewmodels/mis_reservas_view_model.dart';
import 'package:flutter/material.dart';

class MisReservasScreen extends StatefulWidget {
  const MisReservasScreen({
    super.key,
    this.viewModel,
    this.reservas,
    this.usuarioId = 'u1',
  });

  final MisReservasViewModel? viewModel;
  final List<Reserva>? reservas;
  final String usuarioId;

  @override
  State<MisReservasScreen> createState() => _MisReservasScreenState();
}

class _MisReservasScreenState extends State<MisReservasScreen> {
  late final MisReservasViewModel _viewModel =
      widget.viewModel ?? MisReservasViewModel();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _viewModel,
      builder: (context, _) {
        final reservasDisponibles =
            widget.reservas ?? _viewModel.obtenerPorUsuario(widget.usuarioId);
        return Scaffold(
          appBar: AppBar(
            title: const Texto(texto: 'Mis reservas', tipo: TipoTexto.subtitle),
          ),
          body: reservasDisponibles.isEmpty
              ? const _SinReservas()
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  children: [
                    const Texto(
                      texto: 'Tus solicitudes',
                      tipo: TipoTexto.title,
                    ),
                    const SizedBox(height: 8),
                    const Texto(
                      texto: 'Consulta horarios, estados, extras y datos de contacto.',
                    ),
                    const SizedBox(height: 20),
                    ...reservasDisponibles.map(
                      (reserva) => ReservaTarjeta(reserva: reserva),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

class _SinReservas extends StatelessWidget {
  const _SinReservas();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_busy_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            const Texto(
              texto: 'Todavía no tienes reservas',
              tipo: TipoTexto.subtitle,
            ),
            const SizedBox(height: 8),
            const Texto(
              texto: 'Las solicitudes que hagas aparecerán aquí.',
              tipo: TipoTexto.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
