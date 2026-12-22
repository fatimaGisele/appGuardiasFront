class ApiConstants {
  //static const String baseUrl = 'http://127.0.0.1:8000';
  
  static const String baseUrl = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://127.0.0.1:8000',
  );

  //Auth
  static const String login = '$baseUrl/auth/login/';
  static const String register = '$baseUrl/auth/register/';
  static const String tokenRefresh = '$baseUrl/token/refresh/';

  //Turnos
  static const String turnos = '$baseUrl/turnos/';
  static const String misTurnos = '$baseUrl/turnos/mis-turnos/';

  //Usuarios
  static const String usuarios = '$baseUrl/usuarios/';
  static const String cambiarPassword = '$baseUrl/usuarios/cambiar-password/';

  //calendario
  static const String calendario = '$baseUrl/calendario/';

  //estadisticas
  static const String estadisticasEquipos = '$baseUrl/usuarios/estadisticas/';

  //manejoGrupo
  static const String gruposEscalamiento = '$baseUrl/grupo_escalamiento/';
  static const String usuarioGrupo = '$baseUrl/usuario_grupo/';

  //relevos
  static const String misRelevosPendientes = '$baseUrl/relevos/mis-pendientes/';

  //vacaciones
  static const String vacaciones = '$baseUrl/vacaciones/';
  static const String misDiasVacaciones = '$baseUrl/vacaciones/mis-dias/';
  static const String vacacionesPendientes = '$baseUrl/vacaciones/pendientes/';

  //calendario vacacciones regular user
  static const String vacacionesCalendario = '$baseUrl/vacaciones/calendario/';

  //vista del equipo para regular user
  static const String misEquipos = '$baseUrl/usuario_grupo/mi_equipo/';
}
