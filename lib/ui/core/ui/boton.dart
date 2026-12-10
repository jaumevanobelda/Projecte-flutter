import 'package:flutter/material.dart';

enum TipoBoton { principal, secundario }

class Boton extends StatelessWidget {
  const new({
    super.key,
    required this.texto,
    this.tipo = TipoBoton.principal,
    this.onPressed,
  });
  final String texto;
  final TipoBoton tipo;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return FilledButton(
      onPressed: onPressed ?? () => (),
      style: switch (tipo) {
        TipoBoton.principal => FilledButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        ),
        TipoBoton.secundario => FilledButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
        // TipoBoton.volver => FilledButton.styleFrom(backgroundColor: Color(value)),
      },
      child: Text(texto),
    );
  }
}
