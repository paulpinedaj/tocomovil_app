// registro_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class RegistroService {
  static const String baseUrl = "https://tocomovil.cl";

  static Future<Map<String, dynamic>> registrar({
    required String username,
    required String email,
    required String password,
    required String telefono,
  }) async {
    final url = Uri.parse("$baseUrl/api/registrar/");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          "username": username,
          "email": email,
          "password": password,
          "telefono": telefono,
        }),
      );

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['error'] ?? 'Error en el registro');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Validar email
  static bool validarEmail(String email) {
    final emailRegex = RegExp(
        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'
    );
    return emailRegex.hasMatch(email);
  }

  // Validar teléfono chileno (ejemplo)
  static bool validarTelefonoChileno(String telefono) {
    final telefonoRegex = RegExp(r'^(\+?56)?(\s?)(0?)(\s?)[9]\d{8}$');
    return telefonoRegex.hasMatch(telefono.replaceAll(' ', ''));
  }

  // Validar contraseña (mínimo 8 caracteres)
  static bool validarPassword(String password) {
    return password.length >= 8;
  }
}