import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/dialogo_confirmacion.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:entrega_1/ui/acceso/viewmodels/acceso_view_model.dart';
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
  late final AccesoViewModel _viewModel;
  late final _nombreController = TextEditingController(
    text: widget.nombreInicial,
  );
  late final _correoController = TextEditingController(
    text: widget.correoInicial,
  );
  final _contrasenaController = TextEditingController();
  var _mostrarContrasena = false;

  @override
  void initState() {
    super.initState();
    _viewModel = AccesoViewModel(widget.usuarios)
      ..addListener(_actualizar);
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_actualizar)
      ..dispose();
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  bool get _hayCambios =>
      _nombreController.text != widget.nombreInicial ||
      _correoController.text != widget.correoInicial ||
      _contrasenaController.text.isNotEmpty;

  Future<void> _abandonarA(String destino) async {
    if (_hayCambios &&
        !await mostrarDialogoConfirmacion(
          context,
          titulo: 'Descartar cambios',
          mensaje: 'Los datos introducidos se perderán. ¿Quieres continuar?',
          textoConfirmar: 'Descartar',
        )) {
      return;
    }
    if (mounted) context.go(destino);
  }

  void _entrar() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    final usuario = _viewModel.iniciarSesion(
      nombre: _nombreController.text,
      correo: _correoController.text,
      contrasena: _contrasenaController.text,
    );
    if (usuario == null) {
      return;
    }

    widget.onLogin(usuario);
    if (mounted) context.go(widget.destino);
  }

  Future<void> _limpiar() async {
    final confirmar = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Limpiar formulario',
      mensaje: 'Se borrarán los datos introducidos. ¿Quieres continuar?',
      textoConfirmar: 'Limpiar',
    );
    if (!confirmar || !mounted) return;
    _nombreController.clear();
    _correoController.clear();
    _contrasenaController.clear();
    _viewModel.limpiarError();
    _formKey.currentState?.reset();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    print(widget.destino);
    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hayCambios) _abandonarA('/espacios');
      },
      child: SafeArea(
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
                  texto: 'Introduce el nombre, el correo y la contraseña.',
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
                  onChanged: (_) {
                    _viewModel.limpiarError();
                    _actualizar();
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _correoController,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    border: OutlineInputBorder(),
                  ),
                  validator: _validarCorreo,
                  onChanged: (_) {
                    _viewModel.limpiarError();
                    _actualizar();
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _contrasenaController,
                  obscureText: !_mostrarContrasena,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      tooltip: _mostrarContrasena
                          ? 'Ocultar contraseña'
                          : 'Mostrar contraseña',
                      onPressed: () => setState(
                        () => _mostrarContrasena = !_mostrarContrasena,
                      ),
                      icon: Icon(
                        _mostrarContrasena
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                    ),
                  ),
                  validator: (valor) => valor == null || valor.isEmpty
                      ? 'Introduce tu contraseña.'
                      : null,
                  onChanged: (_) {
                    _viewModel.limpiarError();
                    _actualizar();
                  },
                  onFieldSubmitted: (_) => _entrar(),
                ),
                if (_viewModel.error case final error?) ...[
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
                  texto: _viewModel.enviando
                      ? 'Comprobando…'
                      : 'Iniciar sesión',
                  tipo: TipoBoton.principal,
                  onPressed: _viewModel.enviando ? null : _entrar,
                ),
                TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
                const Divider(height: 24),
                Boton(
                  texto: 'Crear una cuenta',
                  tipo: TipoBoton.secundario,
                  onPressed: () => _abandonarA(
                    Uri(
                      path: '/register',
                      queryParameters: {'destino': widget.destino},
                    ).toString(),
                  ),
                ),
                TextButton(
                  onPressed: () => _abandonarA('/espacios'),
                  child: const Text('Explorar espacios sin iniciar sesión'),
                ),
              ],
            ),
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
