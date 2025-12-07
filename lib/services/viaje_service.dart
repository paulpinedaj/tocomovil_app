// lib/services/viaje_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/viaje_model.dart';
import 'auth_service.dart';

class ViajeService {
  static const String baseUrl = "https://tocomovil.cl";

  // Crear un nuevo viaje
  static Future<Viaje> crearViaje(Viaje viaje) async {
    final url = Uri.parse("$baseUrl/api/viajes/crear/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(viaje.toJson()),
      );

      if (response.statusCode == 201) {
        return Viaje.fromJson(jsonDecode(response.body));
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al crear viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener viajes del usuario
  static Future<List<Viaje>> obtenerViajes({String? tipo}) async {
    final Map<String, String> queryParams = {};
    if (tipo != null) {
      queryParams['type'] = tipo;
    }

    final url = Uri.parse("$baseUrl/api/viajes/").replace(
      queryParameters: queryParams,
    );

    final headers = await AuthService.getHeaders();

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        return jsonResponse.map((data) => Viaje.fromJson(data)).toList();
      } else {
        throw Exception('Error al obtener viajes');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener viajes disponibles (para conductores)
  static Future<List<Viaje>> obtenerViajesDisponibles() async {
    final url = Uri.parse("$baseUrl/api/viajes/disponibles/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        final List<dynamic> jsonResponse = jsonDecode(response.body);
        return jsonResponse.map((data) => Viaje.fromJson(data)).toList();
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al obtener viajes disponibles');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Aceptar un viaje (para conductores)
  static Future<void> aceptarViaje(int viajeId) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/aceptar/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.post(url, headers: headers);

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al aceptar viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Iniciar un viaje
  static Future<void> iniciarViaje(int viajeId) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/iniciar/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.post(url, headers: headers);

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al iniciar viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Finalizar un viaje
  static Future<void> finalizarViaje(
      int viajeId, {
        double? tarifaFinal,
        double? distanciaReal,
        int? duracionReal,
      }) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/finalizar/");
    final headers = await AuthService.getHeaders();

    final body = {
      if (tarifaFinal != null) 'tarifa_final': tarifaFinal,
      if (distanciaReal != null) 'distancia_real': distanciaReal,
      if (duracionReal != null) 'duracion_real': duracionReal,
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al finalizar viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Cancelar un viaje
  static Future<void> cancelarViaje(int viajeId) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/cancelar/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.post(url, headers: headers);

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al cancelar viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Calificar un viaje
  static Future<void> calificarViaje(
      int viajeId,
      int calificacion, {
        String? comentarios,
      }) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/calificar/");
    final headers = await AuthService.getHeaders();

    final body = {
      'calificacion': calificacion,
      if (comentarios != null) 'comentarios': comentarios,
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(body),
      );

      if (response.statusCode != 200) {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error al calificar viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Obtener detalles de un viaje específico
  static Future<Viaje> obtenerDetalleViaje(int viajeId) async {
    final url = Uri.parse("$baseUrl/api/viajes/$viajeId/");
    final headers = await AuthService.getHeaders();

    try {
      final response = await http.get(url, headers: headers);

      if (response.statusCode == 200) {
        return Viaje.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Error al obtener detalles del viaje');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}