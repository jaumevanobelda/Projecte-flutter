const rutasProtegidas = ["/espacios", "/reservas", "/perfil", "/reserva"];
const rutasSesion = ["/espacios", "/reservas"];

String _normalizar(String path) => path.length > 1 && path.endsWith('/')
    ? path.substring(0, path.length - 1)
    : path;

String? redirect(Uri uri, bool sesionIniciada) {
  final path = _normalizar(uri.path);
  final rutaProtegida =
      rutasProtegidas.contains(path) || path.startsWith('/reserva/');

  if (rutaProtegida) {
    return sesionIniciada ? null : "/login";
  }
  if (rutasSesion.contains(path) && sesionIniciada) {
    return "/espacios";
  }
  return null;
}
