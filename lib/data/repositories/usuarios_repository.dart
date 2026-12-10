import '../../domain/models/usuario.dart';
import '../models/usuario_dto.dart';
import '../services/datos_simulados_service.dart';

class UsuariosRepository {
  UsuariosRepository({required DatosSimuladosService service})
    : _usuarios = _convertirTodos(service.leerUsuarios()),
      _contrasenas = {
        for (final dto in service.leerUsuarios()) dto.id: dto.contrasena,
      };

  final List<Usuario> _usuarios;
  final Map<String, String> _contrasenas;

  List<Usuario> obtenerTodos() => List.unmodifiable(_usuarios);

  Usuario? obtenerPorId(String id) {
    for (final usuario in _usuarios) {
      if (usuario.id == id) return usuario;
    }
    return null;
  }

  Usuario obtenerUsuarioDemo() {
    final usuario = obtenerPorId('u1');
    if (usuario == null) {
      throw StateError('No existe el usuario demo u1');
    }
    return usuario;
  }

  Usuario? autenticar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    final nombreNormalizado = nombre.trim();
    final correoNormalizado = _normalizarCorreo(correo);
    for (final usuario in _usuarios) {
      if (usuario.nombre.trim() == nombreNormalizado &&
          _normalizarCorreo(usuario.correo) == correoNormalizado &&
          _contrasenas[usuario.id] == contrasena) {
        return usuario;
      }
    }
    return null;
  }

  bool correoRegistrado(String correo) {
    final correoNormalizado = _normalizarCorreo(correo);
    return _usuarios.any(
      (usuario) => _normalizarCorreo(usuario.correo) == correoNormalizado,
    );
  }

  Usuario registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) {
    final nombreNormalizado = nombre.trim();
    final correoNormalizado = _normalizarCorreo(correo);
    if (nombreNormalizado.isEmpty ||
        correoNormalizado.isEmpty ||
        contrasena.isEmpty) {
      throw ArgumentError('El nombre, el correo y la contraseña son obligatorios.');
    }
    if (correoRegistrado(correoNormalizado)) {
      throw StateError('Este correo ya está registrado');
    }

    var siguienteId = _usuarios.length + 1;
    var id = 'u$siguienteId';
    while (obtenerPorId(id) != null) {
      siguienteId++;
      id = 'u$siguienteId';
    }
    final usuario = Usuario(
      id: id,
      nombre: nombreNormalizado,
      correo: correoNormalizado,
    );
    _usuarios.add(usuario);
    _contrasenas[usuario.id] = contrasena;
    return usuario;
  }

  Usuario? obtenerPorCorreo(String correo) {
    final normalizado = _normalizarCorreo(correo);
    for (final usuario in _usuarios) {
      if (_normalizarCorreo(usuario.correo) == normalizado) return usuario;
    }
    return null;
  }

  static String _normalizarCorreo(String correo) => correo.trim().toLowerCase();

  static List<Usuario> _convertirTodos(List<UsuarioDto> dtos) {
    final ids = <String>{};
    final usuarios = <Usuario>[];
    for (final dto in dtos) {
      if (!ids.add(dto.id)) {
        throw StateError('Identificador duplicado en usuarios: ${dto.id}');
      }
      usuarios.add(Usuario(id: dto.id, nombre: dto.nombre, correo: dto.correo));
    }
    return usuarios;
  }
}
