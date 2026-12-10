import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RevisionReservaScreen extends StatefulWidget {
  const RevisionReservaScreen({
    super.key,
    required this.espacioId,
    required this.usuarioId,
    required this.aplicacion,
    this.borrador,
  });

  final String espacioId;
  final String usuarioId;
  final AplicacionRepository aplicacion;
  final ReservaBorrador? borrador;

  @override
  State<RevisionReservaScreen> createState() => _RevisionReservaScreenState();
}

class _RevisionReservaScreenState extends State<RevisionReservaScreen> {
  bool _confirmando = false;
  String? _error;

  void _confirmar(ReservaBorrador borrador) {
    if (_confirmando) return;
    setState(() {
      _confirmando = true;
      _error = null;
    });

    try {
      final reserva = widget.aplicacion.reservas.crear(
        solicitudId: borrador.id,
        espacioId: widget.espacioId,
        usuarioId: widget.usuarioId,
        actividad: borrador.actividad,
        inicio: borrador.inicio,
        fin: borrador.fin,
        asistentes: borrador.asistentes,
        servicioIds: borrador.servicioIds,
      );
      if (mounted) context.go('/reservas/${reserva.id}');
    } on ArgumentError catch (error) {
      setState(() {
        _confirmando = false;
        _error = error.message.toString();
      });
    } on StateError catch (error) {
      setState(() {
        _confirmando = false;
        _error = error.message;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final borrador = widget.borrador;
    final espacio = widget.aplicacion.espacios.obtenerPorId(widget.espacioId);
    if (borrador == null || espacio == null) {
      return Scaffold(
        appBar: AppBar(title: const Texto(texto: 'Revisión')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Texto(
                  texto: 'No se pudo recuperar el borrador de la reserva.',
                ),
                const SizedBox(height: 16),
                Boton(
                  texto: 'Volver al detalle',
                  onPressed: () => context.go('/espacios/${widget.espacioId}'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final extras = espacio.serviciosDisponibles
        .where((servicio) => borrador.servicioIds.contains(servicio.id))
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Texto(texto: 'Revisar reserva', tipo: TipoTexto.subtitle),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        children: [
          Texto(texto: espacio.nombre, tipo: TipoTexto.title),
          const SizedBox(height: 16),
          _DatoRevision(etiqueta: 'Actividad', valor: borrador.actividad),
          _DatoRevision(etiqueta: 'Fecha', valor: _fechaTexto(borrador.inicio)),
          _DatoRevision(
            etiqueta: 'Horario',
            valor: '${_horaTexto(borrador.inicio)}–${_horaTexto(borrador.fin)}',
          ),
          _DatoRevision(
            etiqueta: 'Asistentes',
            valor: '${borrador.asistentes} de ${espacio.aforo}',
          ),
          _DatoRevision(
            etiqueta: 'Contacto',
            valor:
                '${espacio.contacto.nombre} · ${espacio.contacto.telefono} · '
                '${espacio.contacto.correo}',
          ),
          const SizedBox(height: 16),
          const Texto(texto: 'Servicios extra', tipo: TipoTexto.subtitle),
          if (extras.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 8),
              child: Texto(texto: 'Ninguno'),
            )
          else
            ...extras.map(
              (extra) => _DatoRevision(
                etiqueta: extra.nombre,
                valor: _precio(extra.precioCentimos, espacio.moneda),
              ),
            ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Texto(
                    texto: 'Desglose del precio',
                    tipo: TipoTexto.subtitle,
                  ),
                  const SizedBox(height: 10),
                  _DatoRevision(
                    etiqueta: 'Duración',
                    valor: '${borrador.duracionHoras} horas',
                  ),
                  _DatoRevision(
                    etiqueta: 'Tarifa por hora',
                    valor: _precio(espacio.precioHoraCentimos, espacio.moneda),
                  ),
                  _DatoRevision(
                    etiqueta: 'Alquiler',
                    valor: _precio(
                      borrador.alquilerCentimos(espacio),
                      espacio.moneda,
                    ),
                  ),
                  _DatoRevision(
                    etiqueta: 'Extras',
                    valor: _precio(
                      borrador.extrasCentimos(espacio),
                      espacio.moneda,
                    ),
                  ),
                  const Divider(height: 24),
                  _DatoRevision(
                    etiqueta: 'Total',
                    valor: _precio(
                      borrador.totalCentimos(espacio),
                      espacio.moneda,
                    ),
                    destacado: true,
                  ),
                ],
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 20),
          Boton(
            texto: 'Volver a editar',
            tipo: TipoBoton.secundario,
            onPressed: _confirmando
                ? null
                : () => context.go(
                    '/reserva/${widget.espacioId}',
                    extra: borrador,
                  ),
          ),
          const SizedBox(height: 10),
          Boton(
            texto: _confirmando ? 'Confirmando…' : 'Confirmar reserva',
            onPressed: _confirmando ? null : () => _confirmar(borrador),
          ),
          const SizedBox(height: 8),
          const Texto(
            texto: 'La reserva se guardará en memoria y desaparecerá al cerrar la aplicación.',
            tipo: TipoTexto.secondary,
          ),
        ],
      ),
    );
  }
}

class _DatoRevision extends StatelessWidget {
  const _DatoRevision({
    required this.etiqueta,
    required this.valor,
    this.destacado = false,
  });

  final String etiqueta;
  final String valor;
  final bool destacado;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Texto(
              texto: etiqueta,
              tipo: destacado ? TipoTexto.subtitle : TipoTexto.body,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: Texto(
                texto: valor,
                tipo: destacado ? TipoTexto.destacado : TipoTexto.body,
              ),
            ),
          ),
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

String _precio(int centimos, String moneda) =>
    '${(centimos / 100).toStringAsFixed(2)} $moneda';
