import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:entrega_1/ui/acceso/ui/login_screen.dart';
import 'package:entrega_1/ui/acceso/ui/register_screen.dart';
import 'package:entrega_1/ui/espacios/ui/espacio_detalle_screen.dart';
import 'package:entrega_1/ui/espacios/ui/espacios_screen.dart';
import 'package:entrega_1/ui/perfil/ui/perfil_screen.dart';
import 'package:entrega_1/ui/reservas/models/reserva_borrador.dart';
import 'package:entrega_1/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/ui/revision_reserva_screen.dart';
import 'package:entrega_1/ui/reservas/viewmodels/nueva_reserva_view_model.dart';
import 'package:entrega_1/ui/reservas/viewmodels/revision_reserva_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('el acceso muestra errores en nombre y correo obligatorios', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoginScreen(
            onLogin: _ignorarUsuario,
            usuarios: aplicacion.usuarios,
          ),
        ),
      ),
    );

    await tester.tap(find.text('Iniciar sesión'));
    await tester.pumpAndSettle();

    expect(find.text('Introduce tu nombre.'), findsOneWidget);
    expect(find.text('Introduce tu correo electrónico.'), findsOneWidget);
    expect(find.text('Introduce tu contraseña.'), findsOneWidget);
  });

  testWidgets('registro valida el correo repetido y las condiciones', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RegisterScreen(usuarios: aplicacion.usuarios)),
      ),
    );

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Persona Demo');
    await tester.enterText(campos.at(1), 'alex@example.com');
    await tester.enterText(campos.at(2), 'clave-demo');
    await tester.enterText(campos.at(3), 'clave-demo');
    await tester.tap(find.text('Crear cuenta').last);
    await tester.pumpAndSettle();

    expect(find.text('Este correo ya está registrado'), findsOneWidget);
    expect(
      find.text('Debes aceptar las condiciones para continuar.'),
      findsOneWidget,
    );
  });

  testWidgets('registro valida que las contraseñas coincidan', (tester) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RegisterScreen(usuarios: aplicacion.usuarios)),
      ),
    );

    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'Persona Demo');
    await tester.enterText(campos.at(1), 'persona@example.com');
    await tester.enterText(campos.at(2), 'clave-uno');
    await tester.enterText(campos.at(3), 'clave-dos');
    await tester.tap(find.text('Crear cuenta').last);
    await tester.pumpAndSettle();

    expect(find.text('Las contraseñas no coinciden.'), findsOneWidget);
  });

  testWidgets('login y registro permiten mostrar u ocultar la contraseña', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoginScreen(
            onLogin: _ignorarUsuario,
            usuarios: aplicacion.usuarios,
          ),
        ),
      ),
    );

    final contrasenaLogin = find.byType(TextField).at(2);
    expect(tester.widget<TextField>(contrasenaLogin).obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(contrasenaLogin).obscureText, isFalse);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RegisterScreen(usuarios: aplicacion.usuarios)),
      ),
    );
    await tester.pumpAndSettle();

    final contrasenaRegistro = find.byType(TextField).at(2);
    expect(tester.widget<TextField>(contrasenaRegistro).obscureText, isTrue);
    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(contrasenaRegistro).obscureText, isFalse);
  });

  testWidgets('limpiar acceso pide confirmacion antes de borrar', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LoginScreen(
            onLogin: _ignorarUsuario,
            usuarios: aplicacion.usuarios,
            nombreInicial: 'Persona Demo',
            correoInicial: 'persona@example.com',
          ),
        ),
      ),
    );

    await tester.tap(find.text('Limpiar'));
    await tester.pumpAndSettle();
    expect(find.text('Limpiar formulario'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      'Persona Demo',
    );

    await tester.tap(find.text('Limpiar'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Limpiar').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextFormField>(find.byType(TextFormField).first)
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('el registro modificado confirma el abandono', (tester) async {
    final aplicacion = AplicacionRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: RegisterScreen(usuarios: aplicacion.usuarios)),
      ),
    );

    await tester.enterText(find.byType(TextFormField).first, 'Persona Demo');
    await tester.pump();
    expect(tester.widget<PopScope>(find.byType(PopScope)).canPop, isFalse);

    await tester.tap(find.text('Volver al acceso'));
    await tester.pumpAndSettle();
    expect(find.text('Descartar cambios'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(find.text('Crear cuenta'), findsOneWidget);
  });

  testWidgets('cerrar sesion requiere confirmacion', (tester) async {
    var sesionesCerradas = 0;
    await tester.pumpWidget(
      MaterialApp(home: PerfilScreen(onCerrarSesion: () => sesionesCerradas++)),
    );

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('¿Quieres cerrar la sesión actual?'), findsOneWidget);
    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();
    expect(sesionesCerradas, 0);

    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Cerrar sesión').last);
    await tester.pumpAndSettle();
    expect(sesionesCerradas, 1);
  });

  testWidgets('reserva no continúa si asistentes supera el aforo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: NuevaReservaScreen(espacioId: 'e1')),
    );

    final asistentes = find.byType(TextFormField);
    await tester.enterText(asistentes, '21');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Continuar a la revisión'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continuar a la revisión'));
    await tester.pumpAndSettle();

    expect(find.text('El número debe estar entre 1 y 20.'), findsOneWidget);
  });

  testWidgets('el formulario no muestra precio con un horario inválido', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    final futura = DateTime.now().add(const Duration(days: 2));
    final fecha = DateTime(futura.year, futura.month, futura.day);
    final borrador = ReservaBorrador(
      id: 'solicitud-invalida',
      espacioId: 'e1',
      actividad: 'Reunion',
      inicio: DateTime(fecha.year, fecha.month, fecha.day, 12),
      fin: DateTime(fecha.year, fecha.month, fecha.day, 10),
      asistentes: 2,
      servicioIds: const [],
    );
    final viewModel = NuevaReservaViewModel(
      espacios: aplicacion.espacios,
      espacioId: 'e1',
      borrador: borrador,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: NuevaReservaScreen(
          espacioId: 'e1',
          borrador: borrador,
          viewModel: viewModel,
        ),
      ),
    );

    expect(
      find.text('Completa un horario válido para ver el desglose.'),
      findsOneWidget,
    );
    expect(find.textContaining('Duración:'), findsNothing);
    expect(find.textContaining('Alquiler:'), findsNothing);
    expect(find.textContaining('Total:'), findsNothing);
  });

  testWidgets('la revisión oculta el precio y rechaza horario inválido', (
    tester,
  ) async {
    final aplicacion = AplicacionRepository();
    final futura = DateTime.now().add(const Duration(days: 2));
    final fecha = DateTime(futura.year, futura.month, futura.day);
    final borrador = ReservaBorrador(
      id: 'solicitud-invalida',
      espacioId: 'e1',
      actividad: 'Reunion',
      inicio: DateTime(fecha.year, fecha.month, fecha.day, 12),
      fin: DateTime(fecha.year, fecha.month, fecha.day, 10),
      asistentes: 2,
      servicioIds: const [],
    );
    final viewModel = RevisionReservaViewModel(
      aplicacion: aplicacion,
      espacioId: 'e1',
      usuarioId: 'u1',
      borrador: borrador,
    );

    await tester.pumpWidget(
      MaterialApp(home: RevisionReservaScreen(viewModel: viewModel)),
    );

    expect(
      find.text(
        'El horario no es válido. Vuelve a editar la reserva para consultar el precio.',
      ),
      findsOneWidget,
    );
    expect(find.text('Desglose del precio'), findsNothing);
    expect(viewModel.confirmar(), isNull);
    expect(viewModel.error, 'El horario de la reserva no es válido.');
  });

  testWidgets('volver del detalle regresa al listado de espacios', (
    tester,
  ) async {
    final router = _crearRouterEspacios(initialLocation: '/espacios');
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Card).first);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Volver'), findsOneWidget);
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(find.text('Encuentra el espacio ideal'), findsOneWidget);
  });

  testWidgets('volver desde un detalle abierto directamente va al listado', (
    tester,
  ) async {
    final router = _crearRouterEspacios(initialLocation: '/espacios/e1');
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Volver'));
    await tester.pumpAndSettle();

    expect(find.text('Encuentra el espacio ideal'), findsOneWidget);
  });
}

void _ignorarUsuario(Usuario _) {}

GoRouter _crearRouterEspacios({required String initialLocation}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/espacios',
      builder: (context, state) => const EspaciosScreen(),
    ),
    GoRoute(
      path: '/espacios/:id',
      builder: (context, state) =>
          EspacioDetalleScreen(espacioId: state.pathParameters['id']!),
    ),
  ],
);
