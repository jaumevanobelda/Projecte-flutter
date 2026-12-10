import 'package:entrega_1/ui/acceso/ui/login_screen.dart';
import 'package:entrega_1/ui/acceso/ui/register_screen.dart';
import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/ui/core/redirect.dart';
import 'package:entrega_1/ui/core/ui/view_models/sesion_view_model.dart';
import 'package:entrega_1/ui/core/ui/pagina_no_encontrada_screen.dart';
import 'package:entrega_1/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:entrega_1/ui/espacios/ui/espacios_screen.dart';
import 'package:entrega_1/ui/espacios/viewmodels/espacios_view_model.dart';
import 'package:entrega_1/ui/navigation/secciones_screen.dart';
import 'package:entrega_1/ui/perfil/ui/perfil_screen.dart';
import 'package:entrega_1/ui/reservas/ui/mis_reservas_screen.dart';
import 'package:entrega_1/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/ui/reserva_confirmada_screen.dart';
import 'package:entrega_1/ui/reservas/ui/revision_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:entrega_1/ui/reservas/ui/seleccionar_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/viewmodels/mis_reservas_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/nueva_reserva_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/revision_reserva_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/reserva_confirmada_view_model.dart';
import 'package:go_router/go_router.dart';

final AplicacionRepository aplicacionRepository = AplicacionRepository();
final EspaciosViewModel espaciosViewModel = EspaciosViewModel(
  service: aplicacionRepository.service,
);
final MisReservasViewModel misReservasViewModel = MisReservasViewModel(
  repository: aplicacionRepository.reservas,
);
GoRouter crearRouter(SesionViewModel sesion) => GoRouter(
  initialLocation: '/',
  debugLogDiagnostics: true,
  refreshListenable: sesion,
  redirect: (context, state) => redirect(state.uri, sesion.sesionIniciada),
  errorBuilder: (context, state) => const PaginaNoEncontradaScreen(),
  routes: [
    GoRoute(path: '/', redirect: (context, state) => "/espacios"),
    GoRoute(
      path: '/login',
      builder: (context, state) => LoginScreen(
        onLogin: sesion.iniciarSesion,
        usuarios: aplicacionRepository.usuarios,
        destino: state.uri.queryParameters['destino'] ?? "/espacios",
        nombreInicial: state.uri.queryParameters['nombre'] ?? '',
        correoInicial: state.uri.queryParameters['correo'] ?? '',
        cuentaCreada: state.uri.queryParameters['cuentaCreada'] == 'true',
      ),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) => RegisterScreen(
        usuarios: aplicacionRepository.usuarios,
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
              builder: (context, state) =>
                  SeleccionarReservaScreen(viewModel: espaciosViewModel),
            ),
            GoRoute(
              path: '/reserva/:id',
              builder: (context, state) {
                final espacioId = state.pathParameters['id']!;
                final borrador = state.extra is ReservaBorrador
                    ? state.extra! as ReservaBorrador
                    : null;
                return NuevaReservaScreen(
                  espacioId: espacioId,
                  borrador: borrador,
                  viewModel: NuevaReservaViewModel(
                    espacios: aplicacionRepository.espacios,
                    espacioId: espacioId,
                    borrador: borrador,
                  ),
                );
              },
              routes: [
                GoRoute(
                  path: 'revision',
                  builder: (context, state) {
                    final espacioId = state.pathParameters['id']!;
                    final usuarioId = sesion.usuario!.id;
                    return RevisionReservaScreen(
                      viewModel: RevisionReservaViewModel(
                        aplicacion: aplicacionRepository,
                        espacioId: espacioId,
                        usuarioId: usuarioId,
                        borrador: state.extra is ReservaBorrador
                            ? state.extra! as ReservaBorrador
                            : null,
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/reservas',
              builder: (context, state) => MisReservasScreen(
                viewModel: misReservasViewModel,
                usuarioId: sesion.usuario!.id,
              ),
              routes: [
                GoRoute(
                  path: ':id',
                  builder: (context, state) => ReservaConfirmadaScreen(
                    viewModel: ReservaConfirmadaViewModel(
                      aplicacion: aplicacionRepository,
                      reservaId: state.pathParameters['id']!,
                      usuarioId: sesion.usuario!.id,
                    ),
                  ),
                ),
              ],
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
