import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/core/ui/espacio_tarjeta.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SeleccionarReservaScreen extends StatelessWidget {
  const SeleccionarReservaScreen({super.key, required this.viewModel});

  final EspaciosViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final espacios = viewModel.espacios;

    return Scaffold(
      appBar: AppBar(
        title: const Texto(
          texto: 'Seleccionar espacio',
          tipo: TipoTexto.subtitle,
        ),
        centerTitle: false,
      ),
      body: espacios.isEmpty
          ? const _EstadoVacio()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
              children: [
                const Texto(
                  texto: '¿Dónde quieres reservar?',
                  tipo: TipoTexto.title,
                ),
                const SizedBox(height: 8),
                const Texto(
                  texto: 'Elige un espacio para preparar una solicitud de reserva demo.',
                ),
                const SizedBox(height: 20),
                ...espacios.map(
                  (espacio) => EspacioTarjeta(
                    espacio: espacio,
                    onTap: () => context.go('/reserva/${espacio.id}'),
                  ),
                ),
              ],
            ),
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.meeting_room_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 16),
            const Texto(
              texto: 'No hay espacios disponibles',
              tipo: TipoTexto.subtitle,
            ),
            const SizedBox(height: 8),
            const Texto(
              texto: 'Vuelve a intentarlo más tarde.',
              tipo: TipoTexto.secondary,
            ),
          ],
        ),
      ),
    );
  }
}
