const rutasProtegidas = ["/reservas", "/perfil", "/reserva", "/espacios/"];
const rutasSesion = ["/login", "/register"];

String _normalizar(String path) => path.length > 1 && path.endsWith('/')
    ? path.substring(0, path.length - 1)
    : path;

String? redirect(Uri uri, bool sesionIniciada) {
  final path = _normalizar(uri.path);
  final rutaProtegida = path.startsWith(RegExp("(${rutasProtegidas.join("|")})"));


  if (rutaProtegida) {
    return sesionIniciada ? null : "/login?destino=$path";
  }
  if (path.startsWith(RegExp("(${rutasSesion.join("|")})")) && sesionIniciada) {
    return "/espacios";
  }
  return null;
}
