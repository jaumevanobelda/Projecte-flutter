import 'package:entrega_1/router/router.dart';
import 'package:entrega_1/ui/core/ui/view_models/sesion_view_model.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final SesionViewModel _sesion;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _sesion = SesionViewModel();
    _router = crearRouter(_sesion);
  }

  @override
  void dispose() {
    _router.dispose();
    _sesion.dispose();
    super.dispose();
  }

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      title: 'Reservas',
      builder: (context, child) => Scaffold(body: child),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3AA597))
            .copyWith(
              primary: const Color(0xFF3AA597),
              onPrimary: const Color(0xFFFFFFFF),
              secondary: const Color(0xFF9ED8CF),
              onSecondary: const Color(0xFF1F4E5F),
              tertiary: const Color(0xFF1F4E5F),
              onTertiary: const Color(0xFFFFFFFF),
              surface: const Color(0xFFFFFFFF),
              onSurface: const Color(0xFF1F4E5F),
              onSurfaceVariant: const Color(0xFF1F4E5F),
              surfaceContainerHighest: const Color(0xFFEAF6F4),
            ),
        scaffoldBackgroundColor: const Color(0xFFEAF6F4),
        cardColor: const Color(0xFFFFFFFF),
        useMaterial3: true,
      ),
    );
    //   return MaterialApp(
    //     title: 'Reservas',
    //     theme: ThemeData(
    //       colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB))
    //           .copyWith(
    //             primary: const Color(0xFF2563EB),
    //             onPrimary: const Color(0xFFFFFFFF),
    //             secondary: const Color(0xFF0EA5E9),
    //             onSecondary: const Color(0xFF0F172A),
    //             tertiary: const Color(0xFFF59E0B),
    //             onTertiary: const Color(0xFF0F172A),
    //             surface: const Color(0xFFFFFFFF),
    //             onSurface: const Color(0xFF0F172A),
    //           ),
    //       scaffoldBackgroundColor: const Color(0xFFF8FAFC),
    //       cardColor: const Color(0xFFFFFFFF),
    //       useMaterial3: true,
    //     ),
    //     home: _sesionIniciada
    //         ? _PrincipalScreen(usuario: _usuario, onCerrarSesion: _cerrarSesion)
    //         : _mostrarRegistro
    //         ? Scaffold(
    //             body: RegisterScreen(
    //               onRegistrado: _iniciarSesion,
    //               onVolver: () => setState(() => _mostrarRegistro = false),
    //             ),
    //           )
    //         : Scaffold(
    //             body: LoginScreen(
    //               onLogin: _iniciarSesion,
    //               onRegistro: () => setState(() => _mostrarRegistro = true),
    //             ),
    //           ),
    //   );
    // }
  }

  // class _PrincipalScreen extends StatefulWidget {
  //   const _PrincipalScreen({required this.usuario, required this.onCerrarSesion});

  //   final Usuario usuario;
  //   final VoidCallback onCerrarSesion;

  //   @override
  //   State<_PrincipalScreen> createState() => _PrincipalScreenState();
  // }

  // class _PrincipalScreenState extends State<_PrincipalScreen> {
  //   var _indiceSeleccionado = 0;
  //   late final EspaciosViewModel _espaciosViewModel;
  //   late final Espacio _espacioInicial;

  //   @override
  //   void initState() {
  //     super.initState();
  //     _espaciosViewModel = EspaciosViewModel();
  //     if (_espaciosViewModel.espacios.isEmpty) {
  //       throw StateError('No existe el espacio demo inicial');
  //     }
  //     _espacioInicial = _espaciosViewModel.espacios.first;
  //   }

  //   @override
  //   Widget build(BuildContext context) {
  //     final pantallas = [
  //       EspaciosScreen(viewModel: _espaciosViewModel),
  //       NuevaReservaScreen(espacio: _espacioInicial),
  //       const MisReservasScreen(),
  //       PerfilScreen(
  //         usuario: widget.usuario,
  //         onCerrarSesion: widget.onCerrarSesion,
  //       ),
  //     ];

  //     return Scaffold(
  //       body: IndexedStack(index: _indiceSeleccionado, children: pantallas),
  //       bottomNavigationBar: NavigationBar(
  //         selectedIndex: _indiceSeleccionado,
  //         onDestinationSelected: (indice) {
  //           setState(() => _indiceSeleccionado = indice);
  //         },
  //         destinations: const [
  //           NavigationDestination(
  //             icon: Icon(Icons.meeting_room_outlined),
  //             selectedIcon: Icon(Icons.meeting_room),
  //             label: 'Espacios',
  //           ),
  //           NavigationDestination(
  //             icon: Icon(Icons.add_box_outlined),
  //             selectedIcon: Icon(Icons.add_box),
  //             label: 'Reservar',
  //           ),
  //           NavigationDestination(
  //             icon: Icon(Icons.event_note_outlined),
  //             selectedIcon: Icon(Icons.event_note),
  //             label: 'Mis reservas',
  //           ),
  //           NavigationDestination(
  //             icon: Icon(Icons.person_outline),
  //             selectedIcon: Icon(Icons.person),
  //             label: 'Perfil',
  //           ),
  //         ],
  //       ),
  //     );
  //   }
}
