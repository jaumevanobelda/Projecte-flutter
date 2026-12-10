import 'package:entrega_1/data/repositories/usuarios_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:flutter/foundation.dart';

class RegistroViewModel extends ChangeNotifier {
  RegistroViewModel(this._usuarios);

  final UsuariosRepository _usuarios;
  bool _enviando = false;
  String? _error;

  bool get enviando => _enviando;
  String? get error => _error;

  bool validarCorreoDisponible(String correo) {
    if (_usuarios.correoRegistrado(correo)) {
      _error = 'Este correo ya está registrado';
      notifyListeners();
      return false;
    }
    return true;
  }

  Usuario? registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    if (_enviando) return null;
    _enviando = true;
    _error = null;
    notifyListeners();

    try {
      if (!validarCorreoDisponible(correo)) return null;
      return _usuarios.registrar(
        nombre: nombre,
        correo: correo,
        contrasena: contrasena,
      );
    } on StateError catch (error) {
      _error = error.message;
      return null;
    } finally {
      _enviando = false;
      notifyListeners();
    }
  }

  void limpiarError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }
}
