import 'package:go_router/go_router.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/dashboard/screens/home_screen.dart';
import '../features/turnos/screens/crear_turno_screen.dart';
import '../features/calendario/screens/calendario_screen.dart';
import '../features/equipo/screens/equipo_screen.dart';
import '../features/equipo/screens/detalle_equipo_screen.dart';
import '../features/equipo/screens/equipos_screen.dart';
import '../features/equipo/screens/crear_usuario_screen.dart';
import '../features/vacaciones/screens/solicitar_vacacion_screen.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/constants/app_theme.dart';
import '../../../core/services/storage_service.dart';
import '../features/dashboard/screens/regular_user_home_screen.dart';
import '../features/vacaciones/screens/aprobar_vacaciones_screen.dart';
import '../features/equipo/screens/mi_equipo_screen.dart';
import '../features/equipo/screens/editar_usuario_screen.dart';
import '../features/auth/screens/cambio_password_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(path: '/home', builder: (context, state) => const _HomeRouter()),
    GoRoute(
      path: '/cambiar-password',
      builder: (context, state) => const CambiarPasswordScreen(),
 ),
    GoRoute(
      path: '/turnos',
      builder: (context, state) => const CrearTurnoScreen(),
    ),
    GoRoute(
      path: '/turnos/crear',
      builder: (context, state) => const CrearTurnoScreen(),
    ),
    GoRoute(
      path: '/calendario',
      builder: (context, state) => const CalendarioScreen(),
    ),
    GoRoute(path: '/equipo', builder: (context, state) => const EquipoScreen()),
    GoRoute(
      path: '/equipos',
      builder: (context, state) => const EquiposScreen(),
    ),
    GoRoute(
      path: '/equipos/crear-usuario',
      builder: (context, state) => const CrearUsuarioScreen(),
    ),
    GoRoute(
      path: '/equipos/:id',
      builder: (context, state) {
        final grupo = state.extra as Map<String, dynamic>;
        return DetalleEquipoScreen(
          grupoId: int.parse(state.pathParameters['id']!),
          nombreGrupo: grupo['nombre'] ?? 'Equipo',
        );
      },
    ),
    GoRoute(
      path: '/vacaciones/solicitar',
      builder: (context, state) => const SolicitarVacacionScreen(),
    ),
    GoRoute(
      path: '/vacaciones/aprobar',
      builder: (context, state) => const AprobarVacacionesScreen(),
    ),
    GoRoute(
      path: '/mi_equipo',
      builder: (context, state) => const MiEquipoScreen(),
    ),
    GoRoute(
      path: '/equipo/editar_usuario',
      builder: (context, state) {
        final usuario = state.extra as Map<String, dynamic>;
        return EditarUsuarioScreen(usuario: usuario);
      },
    ),
  ],
);

class _HomeRouter extends StatelessWidget {
  const _HomeRouter({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: StorageService.getUserData(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.data == null) {
          // no hay sesion guardada: antes quedaba un spinner infinito
          WidgetsBinding.instance
              .addPostFrameCallback((_) => context.go('/login'));
          return const Scaffold(backgroundColor: AppColors.background);
        }
        final usuario = jsonDecode(snapshot.data!);
        if (usuario['debe_cambiar_password'] == true) {
          // un jefe le restablecio la clave: tiene que elegir una nueva
          WidgetsBinding.instance
              .addPostFrameCallback((_) => context.go('/cambiar-password'));
          return const Scaffold(backgroundColor: AppColors.background);
        }
        final rol = usuario['rol'] ?? '';
        if (rol == 'lider' || rol == 'encargado') {
          return const HomeScreen();
        }
        return const RegularUserHomeScreen();
      },
    );
  }
}
