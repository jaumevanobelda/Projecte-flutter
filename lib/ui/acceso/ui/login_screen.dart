import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key, required this.onLogin, this.destino = "/espacios"});

  final VoidCallback onLogin;
  final String destino;

  @override
  Widget build(BuildContext context) {
    login() {
      onLogin();
      context.go(destino);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Form(
          child: Column(
            children: [
              Texto(texto: 'Login', tipo: TipoTexto.title),
              TextFormField(
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Correo electrónico',
                ),
              ),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(
                  border: UnderlineInputBorder(),
                  labelText: 'Contraseña',
                ),
              ),
              const SizedBox(height: 20),
              Boton(
                texto: 'Iniciar sesión',
                tipo: TipoBoton.principal,
                onPressed: login,
              ),
              const SizedBox(height: 12),
              Boton(
                texto: 'Crear una cuenta',
                tipo: TipoBoton.secundario,
                onPressed: ()=> context.go(Uri(path:"/register",queryParameters: {'destino':destino}).toString()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
