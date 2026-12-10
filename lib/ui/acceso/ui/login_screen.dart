import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onLogin,
    required this.usuarios,
    this.destino = '/espacios',
    this.nombreInicial = '',
    this.correoInicial = '',
    this.cuentaCreada = false,
  });

  final ValueChanged<Usuario> onLogin;
  final UsuariosRepository usuarios;
  final String destino;
  final String nombreInicial;
  final String correoInicial;
  final bool cuentaCreada;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nombreController = TextEditingController(
    text: widget.nombreInicial,
  );
  late final _correoController = TextEditingController(
    text: widget.correoInicial,
  );
  String? _errorAcceso;
  bool _enviando = false;

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    super.dispose();
  }

  void _entrar() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enviando = true;
      _errorAcceso = null;
    });
    final usuario = widget.usuarios.autenticar(
      nombre: _nombreController.text,
      correo: _correoController.text,
    );
    if (usuario == null) {
      setState(() {
        _enviando = false;
        _errorAcceso = 'Los datos de acceso no son correctos';
      });
      return;
    }

    widget.onLogin(usuario);
    if (mounted) context.go(widget.destino);
  }

  void _limpiar() {
    _nombreController.clear();
    _correoController.clear();
    setState(() => _errorAcceso = null);
    _formKey.currentState?.reset();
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
                const Texto(texto: 'Acceso', tipo: TipoTexto.title),
                const SizedBox(height: 8),
                const Texto(
                  texto: 'Introduce el nombre y el correo de tu cuenta.',
                ),
                if (widget.cuentaCreada) ...[
                  const SizedBox(height: 16),
                  const _MensajeAcceso(
                    texto: 'Cuenta creada. Ya puedes iniciar sesión',
                  ),
                ],
                const SizedBox(height: 20),
                TextFormField(
                  controller: _nombreController,
                  textInputAction: TextInputAction.next,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nombre y apellidos',
                    border: OutlineInputBorder(),
                  ),
                  validator: (valor) => valor == null || valor.trim().isEmpty
                      ? 'Introduce tu nombre.'
                      : null,
                  onChanged: (_) => setState(() => _errorAcceso = null),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validarCorreo,
                  onChanged: (_) => setState(() => _errorAcceso = null),
                  onFieldSubmitted: (_) => _entrar(),
                ),
                if (_errorAcceso case final error?) ...[
                  const SizedBox(height: 12),
                  Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Boton(
                  texto: _enviando ? 'Comprobando…' : 'Iniciar sesión',
                  tipo: TipoBoton.principal,
                  onPressed: _enviando ? null : _entrar,
                ),
                TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
                const Divider(height: 24),
                Boton(
                  texto: 'Crear una cuenta',
                  tipo: TipoBoton.secundario,
                  onPressed: () => context.go(
                    Uri(
                      path: '/register',
                      queryParameters: {'destino': widget.destino},
                    ).toString(),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/espacios'),
                  child: const Text('Explorar espacios sin iniciar sesión'),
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

class _MensajeAcceso extends StatelessWidget {
  const _MensajeAcceso({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(padding: const EdgeInsets.all(12), child: Text(texto)),
    );
  }
}
