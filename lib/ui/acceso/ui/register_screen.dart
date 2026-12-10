import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/ui/core/ui/boton.dart';
import 'package:entrega_1/ui/core/ui/dialogo_confirmacion.dart';
import 'package:entrega_1/ui/core/ui/texto.dart';
import 'package:entrega_1/ui/acceso/viewmodels/registro_view_model.dart';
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
  late final RegistroViewModel _viewModel;
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();
  var _mostrarContrasena = false;
  var _condicionesAceptadas = false;

  @override
  void initState() {
    super.initState();
    _viewModel = RegistroViewModel(widget.usuarios)..addListener(_actualizar);
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_actualizar)
      ..dispose();
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    _confirmarContrasenaController.dispose();
    super.dispose();
  }

  void _actualizar() {
    if (mounted) setState(() {});
  }

  bool get _hayCambios =>
      _nombreController.text.isNotEmpty ||
      _correoController.text.isNotEmpty ||
      _contrasenaController.text.isNotEmpty ||
      _confirmarContrasenaController.text.isNotEmpty ||
      _condicionesAceptadas;

  String get _rutaLogin => Uri(
    path: '/login',
    queryParameters: {'destino': widget.destino},
  ).toString();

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

  void _registrar() {
    if (_viewModel.enviando) return;
    FocusScope.of(context).unfocus();
    final formularioValido = _formKey.currentState!.validate();
    final correo = _correoController.text.trim().toLowerCase();
    _viewModel.limpiarError();
    final correoDisponible = _validarCorreo(correo) != null
        ? true
        : _viewModel.validarCorreoDisponible(correo);
    if (!formularioValido || !correoDisponible) return;

    final usuario = _viewModel.registrar(
      nombre: _nombreController.text.trim(),
      correo: correo,
      contrasena: _contrasenaController.text,
    );
    if (usuario == null) return;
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

  Future<void> _limpiar() async {
    final confirmar = await mostrarDialogoConfirmacion(
      context,
      titulo: 'Limpiar formulario',
      mensaje: 'Se borrarán los datos introducidos. ¿Quieres continuar?',
      textoConfirmar: 'Limpiar',
    );
    if (!confirmar || !mounted) return;
    _formKey.currentState?.reset();
    _nombreController.clear();
    _correoController.clear();
    _contrasenaController.clear();
    _confirmarContrasenaController.clear();
    _viewModel.limpiarError();
    setState(() => _condicionesAceptadas = false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hayCambios,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _hayCambios) _abandonarA(_rutaLogin);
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
                  const Texto(texto: 'Crear cuenta', tipo: TipoTexto.title),
                  const SizedBox(height: 8),
                  const Texto(
                    texto: 'Regístrate con tu nombre, correo electrónico y contraseña.',
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _nombreController,
                    onChanged: (_) => _actualizar(),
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
                      errorText: _viewModel.error,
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
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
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
                        ? 'Introduce una contraseña.'
                        : null,
                    onChanged: (_) => _actualizar(),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _confirmarContrasenaController,
                    obscureText: !_mostrarContrasena,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.newPassword],
                    decoration: const InputDecoration(
                      labelText: 'Confirmar contraseña',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => _actualizar(),
                    validator: (valor) {
                      if (valor == null || valor.isEmpty) {
                        return 'Confirma tu contraseña.';
                      }
                      if (valor != _contrasenaController.text) {
                        return 'Las contraseñas no coinciden.';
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
                            final aceptadas = valor ?? false;
                            campo.didChange(aceptadas);
                            setState(() => _condicionesAceptadas = aceptadas);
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
                    texto: _viewModel.enviando
                        ? 'Creando cuenta…'
                        : 'Crear cuenta',
                    tipo: TipoBoton.principal,
                    onPressed: _viewModel.enviando ? null : _registrar,
                  ),
                  TextButton(onPressed: _limpiar, child: const Text('Limpiar')),
                  const SizedBox(height: 8),
                  Boton(
                    texto: 'Volver al acceso',
                    tipo: TipoBoton.secundario,
                    onPressed: () => _abandonarA(_rutaLogin),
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
