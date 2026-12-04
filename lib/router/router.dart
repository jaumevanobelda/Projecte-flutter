import 'package:entrega_1/ui/acceso/ui/login_screen.dart';
import 'package:entrega_1/ui/acceso/ui/register_screen.dart';
import 'package:entrega_1/ui/core/redirect.dart';
import 'package:entrega_1/ui/core/ui/view_models/sesion_view_model.dart';
import 'package:entrega_1/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:entrega_1/ui/espacios/ui/espacios_screen.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/navigation/secciones_screen.dart';
import 'package:entrega_1/ui/perfil/ui/perfil_screen.dart';
import 'package:entrega_1/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:entrega_1/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/ui/seleccionar_reserva_screen.dart';
import 'package:go_router/go_router.dart';

final EspaciosViewModel espaciosViewModel = EspaciosViewModel();
GoRouter crearRouter(SesionViewModel sesion) => GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  refreshListenable: sesion,
  redirect: (context, state) => redirect(state.uri, sesion.sesionIniciada),
  // errorBuilder: (context, state) => const PaginaNoEncontradaScreen(),
  routes: [
    GoRoute(path: '/', redirect: (context, state) => "/espacios"),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(
        onLogin: sesion.iniciarSesion,
        destino: state.uri.queryParameters['destino'] ?? "/espacios",
      ),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => RegisterScreen(
        onRegistrado: sesion.iniciarSesion,
        destino: state.uri.queryParameters['destino'] ?? "/espacios",
      ),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          SeccionesScreen(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/espacios',
              builder: (context, state) =>
                  EspaciosScreen(viewModel: espaciosViewModel),
            ),

            GoRoute(
              path: '/espacios/:id',
              builder: (context, state) =>
                  EspacioDetalleScreen(espacioId: state.pathParameters['id']!),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reserva',
              builder: (context, state) => SeleccionarReservaScreen(viewModel: espaciosViewModel),
            ),
            GoRoute(
              path: '/reserva/:id',
              builder: (context, state) =>
                  NuevaReservaScreen(espacioId: state.pathParameters['id']!),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reservas',
              builder: (context, state) => MisReservasScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/perfil',
              builder: (context, state) => PerfilScreen(
                usuario: sesion.usuario,
                onCerrarSesion: sesion.cerrarSesion,
              ),
            ),
          ],
        ),
      ],
    ),
  ],
);
