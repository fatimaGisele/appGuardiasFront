import 'dart:convert';
import '../constants/api_constants.dart';
import '../models/estadistica_model.dart';
import 'api_client.dart';
import 'storage_service.dart';

class UsuarioService {
  static Future<List<Map<String, dynamic>>> getUsuarios({String? rol}) async {
    String url = ApiConstants.usuarios;
    if (rol != null) url += '?rol=$rol';
    final response = await ApiCliente.get(url);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.cast<Map<String, dynamic>>();
    }
    return [];
  }

  static Future<Map<String, dynamic>> crear({ ///alta de usuario con rol...requiere sesion de lider o encargado...
    required String nombre,
    required String apellido,
    required String email,
    required String telefono,
    required String password,
    required String password2,
    required int rolId,
  }) async {
    final response = await ApiCliente.post(ApiConstants.usuarios, {
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'password': password,
     'password2': password2,
      'rol_id': rolId,
    });
    if (response.statusCode == 201) return {'success': true};
    return {'success': false, 'errors': jsonDecode(response.body)};
  }

/// usuer logueado cambia su contraseña
  static Future<Map<String, dynamic>> cambiarPassword({
    required String actual,
    required String nueva,
    required String nueva2,
  }) async {
    final response = await ApiCliente.post(ApiConstants.cambiarPassword, {
      'vieja_password': actual,
      'new_password': nueva,
      'new_password2': nueva2,
    });
    if (response.statusCode == 200) {
      // ya no hay que pedirle que la cambie
      final raw = await StorageService.getUserData();
      if (raw != null) {
        final usuario = jsonDecode(raw);
        usuario['debe_cambiar_password'] = false;
        await StorageService.saveUser(jsonEncode(usuario));
      }
      return {'success': true};
    }
    return {'success': false, 'error': _mensajeDeError(response.body)};
                     }

  ///el jefe le pone una contrasena temporal
  static Future<Map<String, dynamic>> restablecerPassword(int idUsuario) async {
    final response = await ApiCliente.post(
      '${ApiConstants.usuarios}$idUsuario/restablecer-password/',
      {},
    );
    if (response.statusCode == 200) {
      final datos = jsonDecode(response.body);
      return {'success': true, 'password_temporal': datos['password_temporal']};
    }
    return {'success': false, 'error': _mensajeDeError(response.body)};
  }

  
  static String _mensajeDeError(String cuerpo) {
    try {
      final datos = jsonDecode(cuerpo);
      if (datos is Map && datos.isNotEmpty) {
        final primero = datos.values.first;
        if (primero is List && primero.isNotEmpty) return primero.first.toString();
        return primero.toString();
      }
    } catch (_) {}
    return 'No se pudo completar la operación';
  }


  static Future<List<EstadisticaUsuario>> getEstadisticaEquipo() async {
    final response = await ApiCliente.get(ApiConstants.estadisticasEquipos);
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => EstadisticaUsuario.fromJson(json)).toList();
    }
    return [];
  }
}
