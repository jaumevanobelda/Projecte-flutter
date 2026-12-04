import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({
    super.key,
    required this.onRegistrado,
    this.destino = "/espacios",
  });

  final VoidCallback onRegistrado;
  final String destino;

  @override
  Widget build(BuildContext context) {
    register() {
      onRegistrado();
      context.go(destino);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Form(
          child: Column(
            children: [
              Texto(texto: "Registro", tipo: TipoTexto.title),
              TextFormField(
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Nombre completo',
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Correo electrónico',
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Contraseña',
                ),
              ),
              TextFormField(
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Confirmar contraseña',
                ),
              ),
              Boton(
                texto: 'Crear cuenta demo',
                tipo: TipoBoton.principal,
                onPressed: register,
              ),
              const SizedBox(height: 12),
              Boton(
                texto: 'Volver al acceso',
                tipo: TipoBoton.secundario,
                onPressed: () => context.go('/login'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
