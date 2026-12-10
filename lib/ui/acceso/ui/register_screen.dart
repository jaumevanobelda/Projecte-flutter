import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    required this.usuarios,
    this.destino = "/espacios",
  });

  final UsuariosRepository usuarios;
  final String destino;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _confirmarCorreoController = TextEditingController();
  bool _enviando = false;
  String? _errorCorreo;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _confirmarCorreoController.dispose();
    super.dispose();
  }

  void _registrar() {
    if (_enviando) return;
    FocusScope.of(context).unfocus();
    final formularioValido = _formKey.currentState!.validate();
    final correo = _correoController.text.trim().toLowerCase();
    final correoDuplicado =
        _validarCorreo(correo) == null &&
        widget.usuarios.correoRegistrado(correo);
    setState(
      () => _errorCorreo = correoDuplicado
          ? 'Este correo ya está registrado'
          : null,
    );
    if (!formularioValido || correoDuplicado) return;

    setState(() => _enviando = true);
    final usuario = widget.usuarios.registrar(
      nombre: _nombreController.text.trim(),
      correo: correo,
    );
    final destino = Uri(
      path: '/login',
      queryParameters: {
        'destino': widget.destino,
        'nombre': usuario.nombre,
        'correo': usuario.correo,
        'cuentaCreada': 'true',
      },
    );
    context.go(destino.toString());
  }

  void _limpiar() {
    _formKey.currentState?.reset();
    _nombreController.clear();
    _correoController.clear();
    _confirmarCorreoController.clear();
    setState(() => _errorCorreo = null);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Texto(texto: 'Crear cuenta', tipo: TipoTexto.title),
                const SizedBox(height: 8),
                const Texto(
                  texto: 'Regístrate con tu nombre y correo electrónico.',
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nombreController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nombre y apellidos',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Introduce tu nombre y apellidos.'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: 'Correo electrónico',
                    border: const OutlineInputBorder(),
                    errorText: _errorCorreo,
                  ),
                  validator: _validarCorreo,
                  onChanged: (_) => setState(() => _errorCorreo = null),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _confirmarCorreoController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Confirmar correo electrónico',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) {
                    final resultado = _validarCorreo(valor);
                    if (resultado != null) return resultado;
                    if (valor!.trim().toLowerCase() !=
                        _correoController.text.trim().toLowerCase()) {
                      return 'Los correos electrónicos no coinciden.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                FormField<bool>(
                  initialValue: false,
                  validator: (valor) => valor == true
                      ? null
                      : 'Debes aceptar las condiciones para continuar.',
                  builder: (campo) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: campo.value ?? false,
                        title: const Text('Acepto las condiciones de uso'),
                        controlAffinity: ListTileControlAffinity.leading,
                        onChanged: (valor) {
                          campo.didChange(valor ?? false);
                        },
                      ),
                      if (campo.errorText != null)
                        Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Text(
                            campo.errorText!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Boton(
                  texto: _enviando ? 'Creando cuenta…' : 'Crear cuenta',
                  tipo: TipoBoton.principal,
                  onPressed: _enviando ? null : _registrar,
                ),
                TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
                const SizedBox(height: 8),
                Boton(
                  texto: 'Volver al acceso',
                  tipo: TipoBoton.secundario,
                  onPressed: () => context.go(
                    Uri(
                      path: '/login',
                      queryParameters: {'destino': widget.destino},
                    ).toString(),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String? _validarCorreo(String? valor) {
  final correo = valor?.trim() ?? '';
  if (correo.isEmpty) return 'Introduce tu correo electrónico.';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
    return 'Introduce un correo electrónico válido.';
  }
  return null;
}
