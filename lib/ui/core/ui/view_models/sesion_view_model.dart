import 'package:flutter/material.dart';
import 'package:entrega_1/domain/models/usuario.dart';

class SesionViewModel extends ChangeNotifier {
  bool _sesionIniciada = false;
  bool get sesionIniciada => _sesionIniciada;
  final Usuario _usuario = const Usuario(
    id: 'u1',
    nombre: 'Alex Lopez',
    correo: 'alex@example.com',
  );
  Usuario get usuario => _usuario;

  void iniciarSesion() {
    _sesionIniciada = true;
    notifyListeners();
  }

  void cerrarSesion() {
    _sesionIniciada = false;
    notifyListeners();
  }
}
