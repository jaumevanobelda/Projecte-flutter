import 'package:flutter/material.dart';

enum TipoTexto { title, subtitle, body, secondary, destacado }

class Texto extends StatelessWidget {
  const Texto({
    super.key,
    required this.texto,
    this.tipo = TipoTexto.body,
    this.maxLines,
    this.overflow,
  });
  final String texto;
  final TipoTexto tipo;
  final int? maxLines;
  final TextOverflow? overflow;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textStyle = switch (tipo) {
      TipoTexto.title => TextStyle(
        fontSize: 30,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
      ),
      TipoTexto.subtitle => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        color: colorScheme.onSurface,
      ),
      TipoTexto.body => TextStyle(fontSize: 16, color: colorScheme.onSurface),
      TipoTexto.secondary => TextStyle(
        fontSize: 14,
        color: colorScheme.onSurfaceVariant,
      ),
      TipoTexto.destacado => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: colorScheme.primary,
      ),
    };

    return Text(
      texto,
      maxLines: maxLines,
      overflow: overflow,
      style: textStyle,
    );
  }
}
