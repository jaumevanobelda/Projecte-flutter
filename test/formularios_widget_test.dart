import 'package:entrega_1/data/repositories/aplicacion_repository.dart';
import 'package:entrega_1/domain/models/usuario.dart';
import 'package:entrega_1/ui/acceso/ui/login_screen.dart';
import 'package:entrega_1/ui/acceso/ui/register_screen.dart';
import 'package:entrega_1/ui/reservas/ui/nueva_reserva_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
    await tester.enterText(campos.at(2), 'alex@example.com');
    await tester.tap(find.text('Crear cuenta').last);
    await tester.pumpAndSettle();

    expect(find.text('Este correo ya está registrado'), findsOneWidget);
    expect(
      find.text('Debes aceptar las condiciones para continuar.'),
      findsOneWidget,
    );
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
}

void _ignorarUsuario(Usuario _) {}
