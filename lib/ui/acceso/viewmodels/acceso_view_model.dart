import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class AccesoViewModel extends ChangeNotifier {
  AccesoViewModel(this._usuarios);

  final UsuariosRepository _usuarios;
  bool _enviando = false;
  String? _error;

  bool get enviando => _enviando;
  String? get error => _error;

  Usuario? iniciarSesion({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    if (_enviando) return null;
    _enviando = true;
    _error = null;
    notifyListeners();

    final usuario = _usuarios.autenticar(
      nombre: nombre,
      correo: correo,
      contrasena: contrasena,
    );
    _enviando = false;
    if (usuario == null) {
      _error = 'Los datos de acceso no son correctos';
    }
    notifyListeners();
    return usuario;
  }

  void limpiarError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
