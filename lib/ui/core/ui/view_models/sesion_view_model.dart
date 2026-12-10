import 'package:flutter/material.dart';
import 'package:entrega_1/domain/models/usuario.dart';

class SesionViewModel extends ChangeNotifier {
  Usuario? _usuario;
  bool get sesionIniciada => _usuario != null;
  Usuario? get usuario => _usuario;

  void iniciarSesion(Usuario usuario) {
    _usuario = usuario;
    notifyListeners();
  }

  void cerrarSesion() {
    _usuario = null;
    notifyListeners();
  }
}
