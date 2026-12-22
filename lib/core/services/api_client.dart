import 'dart:convert';
import 'storage_service.dart';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

enum _Renovacion { renovado, sesionInvalida, sinConexion }

class ApiCliente {
  static void Function()? alExpirarSesion;
  static Future<_Renovacion>? _renovando;

  static Future<Map<String, String>> _authHeaders() async {
    final token = await StorageService.getAccessToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  static Future<http.Response> _enviar(
    Future<http.Response> Function(Map<String, String> headers) peticion,
  ) async {
    final respuesta = await peticion(await _authHeaders());
    if (respuesta.statusCode != 401) return respuesta;
    final resultado = await _renovarToken();
    if (resultado == _Renovacion.renovado) {
      return peticion(await _authHeaders());
    }
    if (resultado == _Renovacion.sesionInvalida) {
      await StorageService.clearAll();
      alExpirarSesion?.call();
    }
    return respuesta;
   }
  

  static Future<_Renovacion> _renovarToken() {
      return _renovando ??=
          _pedirTokenNuevo().whenComplete(() => _renovando = null);
    }

  static Future<_Renovacion> _pedirTokenNuevo() async {
    final refresh = await StorageService.getRefreshToken();
    if (refresh == null) return _Renovacion.sesionInvalida;
    try {
      final respuesta = await http.post(
        Uri.parse(ApiConstants.tokenRefresh),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'refresh': refresh}),
      );
      if (respuesta.statusCode == 200) {
        final datos = jsonDecode(respuesta.body);
        await StorageService.saveTokens(
          accessToken: datos['access'],
          // el servidor rota el refresh token: se guarda el nuevo
          refreshToken: datos['refresh'] ?? refresh,
        );
        return _Renovacion.renovado;
      }
      
      if (respuesta.statusCode == 400 || respuesta.statusCode == 401) {
        return _Renovacion.sesionInvalida;
      }
      return _Renovacion.sinConexion; // error del servidor: no se cierra la sesion
    } catch (_) {
      return _Renovacion.sinConexion; // sin red: no se cierra la sesion
    }
   }

  static Future<http.Response> get(String url) =>
      _enviar((headers) => http.get(Uri.parse(url), headers: headers));

  static Future<http.Response> post(String url, Map<String, dynamic> body) =>
      _enviar((headers) =>
          http.post(Uri.parse(url), headers: headers, body: jsonEncode(body)));

  static Future<http.Response> put(String url, Map<String, dynamic> body) =>
      _enviar((headers) =>
          http.put(Uri.parse(url), headers: headers, body: jsonEncode(body)));

  static Future<http.Response> patch(String url, Map<String, dynamic> body) =>
      _enviar((headers) =>
          http.patch(Uri.parse(url), headers: headers, body: jsonEncode(body)));

  static Future<http.Response> delete(String url) =>
      _enviar((headers) => http.delete(Uri.parse(url), headers: headers));
 }

