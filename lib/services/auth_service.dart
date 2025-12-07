// auth_service.dart - VERSIÓN COMPLETA CON TODAS LAS MEJORAS
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthService {
  static const String baseUrl = "https://tocomovil.cl";
  static final FlutterSecureStorage _storage = FlutterSecureStorage();

  // Login con JWT - Usando CustomTokenObtainPairView que ya devuelve datos completos
  static Future<Map<String, dynamic>> login(String username, String password) async {
    final url = Uri.parse("$baseUrl/api/login/");

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          "username": username,
          "password": password,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Guardar tokens
        await _storage.write(key: 'access_token', value: data['access']);
        await _storage.write(key: 'refresh_token', value: data['refresh']);

        // Guardar TODOS los datos del usuario usando el método mejorado
        await _saveUserData(data);

        return data;
      } else {
        final errorData = jsonDecode(response.body);
        throw Exception(errorData['detail'] ?? 'Credenciales incorrectas');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }

  // Guardar todos los datos del usuario
  static Future<void> _saveUserData(Map<String, dynamic> data) async {
    // Tokens
    await _storage.write(key: 'access_token', value: data['access'] ?? '');
    await _storage.write(key: 'refresh_token', value: data['refresh'] ?? '');

    // Datos básicos del usuario Django
    await _storage.write(key: 'user_id', value: data['user_id']?.toString() ?? '');
    await _storage.write(key: 'username', value: data['username'] ?? '');
    await _storage.write(key: 'email', value: data['email'] ?? '');
    await _storage.write(key: 'is_staff', value: (data['is_staff'] ?? false).toString());
    await _storage.write(key: 'is_active', value: (data['is_active'] ?? true).toString());

    // Datos del perfil extendido (Usuario model)
    await _storage.write(key: 'tipo_usuario', value: data['tipo_usuario'] ?? 'PASAJERO');
    await _storage.write(key: 'primer_nombre', value: data['primer_nombre'] ?? '');
    await _storage.write(key: 'segundo_nombre', value: data['segundo_nombre'] ?? '');
    await _storage.write(key: 'apellido_paterno', value: data['apellido_paterno'] ?? '');
    await _storage.write(key: 'apellido_materno', value: data['apellido_materno'] ?? '');
    await _storage.write(key: 'rut', value: data['rut'] ?? '');
    await _storage.write(key: 'telefono', value: data['telefono'] ?? '');
    await _storage.write(key: 'direccion', value: data['direccion'] ?? '');
    await _storage.write(key: 'numero', value: data['numero'] ?? '');
    await _storage.write(key: 'comuna', value: data['comuna'] ?? '');
    await _storage.write(key: 'nacionalidad', value: data['nacionalidad'] ?? '');
    await _storage.write(key: 'genero', value: data['genero'] ?? '');
    await _storage.write(key: 'edad', value: data['edad']?.toString() ?? '');

    // Estado de verificación
    await _storage.write(key: 'verificado', value: (data['verificado'] ?? false).toString());
    await _storage.write(key: 'estado_verificacion', value: data['estado_verificacion'] ?? 'PENDIENTE');
    await _storage.write(key: 'observaciones_rechazo', value: data['observaciones_rechazo'] ?? '');

    // Campos de conductor
    await _storage.write(key: 'registrado_resta_conductor',
        value: (data['registrado_resta_conductor'] ?? false).toString());
    await _storage.write(key: 'curso_seguridad_vial',
        value: (data['curso_seguridad_vial'] ?? false).toString());

    // Estado de la cuenta
    await _storage.write(key: 'activo', value: (data['activo'] ?? true).toString());
    await _storage.write(key: 'slug_perfil', value: data['slug_perfil'] ?? '');

    // Fechas
    if (data['fecha_nacimiento'] != null) {
      await _storage.write(key: 'fecha_nacimiento', value: data['fecha_nacimiento']);
    }
    if (data['creado'] != null) {
      await _storage.write(key: 'creado', value: data['creado']);
    }
    if (data['actualizado'] != null) {
      await _storage.write(key: 'actualizado', value: data['actualizado']);
    }
  }

  // Método para actualizar perfil completo - VERSIÓN FINAL CORREGIDA
  static Future<Map<String, dynamic>> actualizarPerfil(Map<String, dynamic> datos) async {
    print('=== INICIANDO ACTUALIZACIÓN DE PERFIL ===');
    print('Datos a enviar: $datos');

    final url = Uri.parse("$baseUrl/api/perfil/actualizar/");

    try {
      // Obtener token directamente
      final token = await _storage.read(key: 'access_token');
      if (token == null || token.isEmpty) {
        print('ERROR: Token no disponible o vacío');
        return {
          'success': false,
          'error': 'No autenticado. Por favor, inicia sesión nuevamente.'
        };
      }

      print('Token disponible (primeros 20 chars): ${token.length > 20 ? "${token.substring(0, 20)}..." : token}');

      // Validar campos obligatorios
      if (datos['telefono'] == null || datos['telefono'].toString().trim().isEmpty) {
        return {
          'success': false,
          'error': 'El teléfono es obligatorio'
        };
      }

      if (datos['email'] == null || datos['email'].toString().trim().isEmpty) {
        return {
          'success': false,
          'error': 'El email es obligatorio'
        };
      }

      // Validar email
      final email = datos['email'].toString();
      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
        return {
          'success': false,
          'error': 'Ingresa un email válido'
        };
      }

      // Preparar payload
      final Map<String, dynamic> payload = {
        'primer_nombre': datos['primer_nombre']?.toString() ?? '',
        'segundo_nombre': datos['segundo_nombre']?.toString() ?? '',
        'apellido_paterno': datos['apellido_paterno']?.toString() ?? '',
        'apellido_materno': datos['apellido_materno']?.toString() ?? '',
        'rut': datos['rut']?.toString() ?? '',
        'fecha_nacimiento': datos['fecha_nacimiento']?.toString() ?? '',
        'edad': datos['edad'] != null && datos['edad'].toString().isNotEmpty
            ? int.tryParse(datos['edad'].toString()) ?? 0
            : 0,
        'nacionalidad': datos['nacionalidad']?.toString() ?? '',
        'genero': datos['genero']?.toString() ?? '',
        'direccion': datos['direccion']?.toString() ?? '',
        'numero': datos['numero']?.toString() ?? '',
        'comuna': datos['comuna']?.toString() ?? '',
        'telefono': datos['telefono'].toString(),
        'email': email,
      };

      print('Payload preparado: $payload');
      print('URL: $url');
      print('Token length: ${token.length}');

      // IMPORTANTE: Usar POST y asegurar que el header Authorization sea correcto
      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',  // Asegurar que tenga "Bearer "
      };

      print('Headers: $headers');

      final response = await http.post(
        url,
        headers: headers,
        body: json.encode(payload),
      );

      print('=== RESPUESTA DEL SERVIDOR ===');
      print('Status code: ${response.statusCode}');
      print('Response headers: ${response.headers}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        try {
          final data = jsonDecode(response.body);

          print('Respuesta exitosa: $data');

          // Actualizar datos locales
          if (data['datos'] != null) {
            final datosActualizados = data['datos'] as Map<String, dynamic>;
            await _updateLocalData(datosActualizados);
          }

          return {
            'success': true,
            'message': data['mensaje'] ?? 'Perfil actualizado correctamente',
            'data': data
          };
        } catch (e) {
          print('Error parseando respuesta JSON: $e');
          return {
            'success': false,
            'error': 'Error procesando respuesta del servidor'
          };
        }
      } else if (response.statusCode == 403 || response.statusCode == 401) {
        print('ERROR ${response.statusCode}: Problema de autenticación');

        // Leer el mensaje de error específico
        try {
          final errorData = jsonDecode(response.body);
          print('Error details: $errorData');

          // Si el error es específico sobre credenciales, forzar logout
          if (errorData['detail']?.contains('credenciales') == true ||
              errorData['detail']?.contains('authentication') == true) {
            print('Credenciales inválidas, cerrando sesión...');
            await logout();
            return {
              'success': false,
              'error': 'Sesión expirada. Por favor, inicia sesión nuevamente.'
            };
          }
        } catch (e) {
          print('Error parsing error response: $e');
        }

        // Intentar refrescar token
        print('Intentando refrescar token debido a error ${response.statusCode}...');
        final newToken = await refreshToken();
        if (newToken != null) {
          print('Token refrescado exitosamente, reintentando...');
          return await actualizarPerfil(datos);
        }

        return {
          'success': false,
          'error': 'Error de autenticación (${response.statusCode})'
        };
      } else if (response.statusCode == 404) {
        print('ERROR 404: Endpoint no encontrado');
        return {
          'success': false,
          'error': 'El servidor no responde. Verifica la URL del endpoint.'
        };
      } else if (response.statusCode == 400) {
        print('ERROR 400: Bad Request');
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? errorData['detail'] ?? 'Error en los datos enviados'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Error en los datos enviados'
          };
        }
      } else if (response.statusCode == 500) {
        print('ERROR 500: Error interno del servidor');
        try {
          final errorData = jsonDecode(response.body);
          return {
            'success': false,
            'error': errorData['error'] ?? 'Error interno del servidor'
          };
        } catch (e) {
          return {
            'success': false,
            'error': 'Error interno del servidor'
          };
        }
      } else {
        print('ERROR ${response.statusCode}: Respuesta inesperada');
        return {
          'success': false,
          'error': 'Error del servidor (${response.statusCode}) - ${response.body}'
        };
      }
    } catch (e) {
      print('=== EXCEPCIÓN EN ACTUALIZAR PERFIL ===');
      print('Error: $e');

      if (e is http.ClientException) {
        return {
          'success': false,
          'error': 'Error de conexión: ${e.message}'
        };
      }

      return {
        'success': false,
        'error': 'Error inesperado: ${e.toString()}'
      };
    }
  }

  // Helper para actualizar datos locales
  static Future<void> _updateLocalData(Map<String, dynamic> nuevosDatos) async {
    for (final entry in nuevosDatos.entries) {
      if (entry.value != null) {
        await _storage.write(key: entry.key, value: entry.value.toString());
      }
    }

    // También actualizar email si cambió
    if (nuevosDatos['email'] != null) {
      await _storage.write(key: 'email', value: nuevosDatos['email']);
    }
  }

  // Obtener perfil completo desde el backend (para actualizar datos)
  static Future<Map<String, dynamic>> obtenerPerfilCompleto() async {
    print('=== OBTENIENDO PERFIL COMPLETO ===');
    final url = Uri.parse("$baseUrl/api/perfil/completo/");

    try {
      final headers = await getHeaders();
      print('URL: $url');

      final response = await http.get(url, headers: headers);

      print('Status code: ${response.statusCode}');
      print('Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Actualizar datos en storage
        await _saveUserData(data);

        return {
          'success': true,
          'data': data,
          'message': 'Perfil actualizado correctamente'
        };
      } else if (response.statusCode == 404) {
        print('ERROR: Endpoint /api/perfil/completo/ no encontrado');
        return {
          'success': false,
          'error': 'Endpoint no encontrado. Usando datos locales.'
        };
      } else {
        print('ERROR ${response.statusCode}: ${response.body}');
        return {
          'success': false,
          'error': 'Error al obtener perfil: ${response.statusCode}'
        };
      }
    } catch (e) {
      print('Error en obtenerPerfilCompleto: $e');
      return {
        'success': false,
        'error': 'Error de conexión: $e'
      };
    }
  }

  // Obtener token de acceso
  static Future<String?> getAccessToken() async {
    return await _storage.read(key: 'access_token');
  }

  // Verificar si está autenticado
  static Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  // Cerrar sesión
  static Future<void> logout() async {
    await _storage.deleteAll();
  }

  // Refrescar token
  static Future<String?> refreshToken() async {
    final refreshToken = await _storage.read(key: 'refresh_token');
    if (refreshToken == null) {
      print('No hay refresh token disponible');
      return null;
    }

    final url = Uri.parse("$baseUrl/api/login/refresh/");

    try {
      print('Refrescando token...');
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'refresh': refreshToken}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _storage.write(key: 'access_token', value: data['access']);
        print('Token refrescado exitosamente');
        return data['access'];
      } else {
        print('Error refrescando token: ${response.statusCode}');
        await logout();
        return null;
      }
    } catch (e) {
      print('Error en refreshToken: $e');
      return null;
    }
  }

  // Obtener headers con token
  static Future<Map<String, String>> getHeaders() async {
    String? token = await getAccessToken();

    if (token == null) {
      return {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // Obtener un valor almacenado
  static Future<String?> getStoredValue(String key) async {
    return await _storage.read(key: key);
  }

  // Obtener todos los datos del usuario
  static Future<Map<String, String?>> getUserData() async {
    final keys = [
      'user_id', 'username', 'email', 'tipo_usuario',
      'telefono', 'primer_nombre', 'segundo_nombre',
      'apellido_paterno', 'apellido_materno', 'rut',
      'direccion', 'numero', 'comuna', 'nacionalidad',
      'genero', 'edad', 'verificado', 'estado_verificacion',
      'registrado_resta_conductor', 'curso_seguridad_vial',
      'activo', 'slug_perfil', 'fecha_nacimiento'
    ];

    final Map<String, String?> userData = {};

    for (final key in keys) {
      userData[key] = await _storage.read(key: key);
    }

    return userData;
  }

  // Obtener datos del usuario para mostrar en perfil
  static Future<Map<String, dynamic>> getProfileDisplayData() async {
    final data = await getUserData();

    return {
      'nombre_completo': _getFullName(data),
      'email': data['email'] ?? '',
      'telefono': data['telefono'] ?? 'No disponible',
      'tipo_usuario': _getTipoUsuarioText(data['tipo_usuario']),
      'direccion_completa': _getDireccionCompleta(data),
      'rut': data['rut'] ?? 'No disponible',
      'estado_verificacion': data['estado_verificacion'] ?? 'PENDIENTE',
      'verificado': data['verificado'] == 'true',
      'es_conductor': _esConductor(data['tipo_usuario']),
      'es_pasajero': _esPasajero(data['tipo_usuario']),
    };
  }

  // Método para obtener nombre completo
  static Future<String?> getFullName() async {
    final data = await getUserData();
    return _getFullName(data);
  }

  static String _getFullName(Map<String, String?> data) {
    final nombre = data['primer_nombre'] ?? '';
    final apellido = data['apellido_paterno'] ?? '';

    if (nombre.isNotEmpty && apellido.isNotEmpty) {
      return '$nombre $apellido';
    } else if (nombre.isNotEmpty) {
      return nombre;
    } else {
      return data['username'] ?? 'Usuario';
    }
  }

  static String _getTipoUsuarioText(String? tipo) {
    switch (tipo) {
      case 'CONDUCTOR':
        return 'Conductor';
      case 'PASAJERO':
        return 'Pasajero';
      case 'AMBOS':
        return 'Conductor y Pasajero';
      default:
        return 'Pasajero';
    }
  }

  static String _getDireccionCompleta(Map<String, String?> data) {
    final direccion = data['direccion'] ?? '';
    final numero = data['numero'] ?? '';
    final comuna = data['comuna'] ?? '';

    final parts = [direccion];
    if (numero.isNotEmpty) parts.add('N° $numero');
    if (comuna.isNotEmpty) parts.add(comuna);

    return parts.join(', ');
  }

  static bool _esConductor(String? tipo) {
    return tipo == 'CONDUCTOR' || tipo == 'AMBOS';
  }

  static bool _esPasajero(String? tipo) {
    return tipo == 'PASAJERO' || tipo == 'AMBOS';
  }

  // Actualizar un valor almacenado
  static Future<void> updateStoredValue(String key, String value) async {
    await _storage.write(key: key, value: value);
  }

  // Verificar si el usuario es conductor
  static Future<bool> isConductor() async {
    final tipo = await _storage.read(key: 'tipo_usuario');
    return tipo == 'CONDUCTOR' || tipo == 'AMBOS';
  }

  // Verificar si el usuario es pasajero
  static Future<bool> isPasajero() async {
    final tipo = await _storage.read(key: 'tipo_usuario');
    return tipo == 'PASAJERO' || tipo == 'AMBOS';
  }

  // Función para actualizar datos locales después de editar perfil
  static Future<void> updateProfileData(Map<String, dynamic> nuevosDatos) async {
    for (final entry in nuevosDatos.entries) {
      if (entry.value != null) {
        await _storage.write(key: entry.key, value: entry.value.toString());
      }
    }
  }

  // Función genérica para hacer peticiones con manejo de token
  static Future<http.Response> authenticatedRequest(
      String method,
      String endpoint, {
        Map<String, dynamic>? body,
      }) async {
    final url = Uri.parse("$baseUrl$endpoint");
    final headers = await getHeaders();

    http.Response response;

    switch (method.toUpperCase()) {
      case 'GET':
        response = await http.get(url, headers: headers);
        break;
      case 'POST':
        response = await http.post(
          url,
          headers: headers,
          body: json.encode(body),
        );
        break;
      case 'PUT':
        response = await http.put(
          url,
          headers: headers,
          body: json.encode(body),
        );
        break;
      case 'DELETE':
        response = await http.delete(url, headers: headers);
        break;
      default:
        throw Exception('Método HTTP no soportado: $method');
    }

    // Si el token expiró (401), intentar refrescar
    if (response.statusCode == 401) {
      final newToken = await refreshToken();
      if (newToken != null) {
        // Reintentar la petición con el nuevo token
        return await authenticatedRequest(method, endpoint, body: body);
      } else {
        // Si no se puede refrescar, hacer logout
        await logout();
        throw Exception('Sesión expirada. Por favor, inicia sesión nuevamente.');
      }
    }

    return response;
  }

  // Limpiar datos de usuario (sin cerrar sesión)
  static Future<void> clearUserData() async {
    final keys = await _storage.readAll();
    final tokens = {
      'access_token': keys['access_token'],
      'refresh_token': keys['refresh_token'],
    };

    await _storage.deleteAll();

    // Restaurar solo los tokens
    if (tokens['access_token'] != null) {
      await _storage.write(key: 'access_token', value: tokens['access_token']!);
    }
    if (tokens['refresh_token'] != null) {
      await _storage.write(key: 'refresh_token', value: tokens['refresh_token']!);
    }
  }

  // Método de prueba para verificar conexión
  static Future<Map<String, dynamic>> testConnection() async {
    final url = Uri.parse("$baseUrl/api/perfil/");

    try {
      final headers = await getHeaders();
      print('Test Connection - URL: $url');
      print('Test Connection - Headers: $headers');

      final response = await http.get(url, headers: headers);

      print('Test Connection - Status: ${response.statusCode}');
      print('Test Connection - Body: ${response.body}');

      return {
        'status': response.statusCode,
        'body': response.body,
        'success': response.statusCode == 200
      };
    } catch (e) {
      print('Test Connection - Error: $e');
      return {
        'success': false,
        'error': e.toString()
      };
    }
  }

  // Verificar si el token es válido
  static Future<bool> verifyToken() async {
    final token = await getAccessToken();
    if (token == null) return false;

    final url = Uri.parse("$baseUrl/api/perfil/");

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Método para VERIFICAR la autenticación
  static Future<Map<String, dynamic>> verificarAutenticacion() async {
    print('=== VERIFICANDO AUTENTICACIÓN ===');

    final token = await _storage.read(key: 'access_token');
    print('Token en storage: ${token != null ? "SÍ (${token.length} chars)" : "NO"}');

    if (token == null) {
      return {
        'success': false,
        'error': 'No hay token almacenado'
      };
    }

    // Probar con un endpoint simple
    final url = Uri.parse("$baseUrl/api/perfil/");

    try {
      final response = await http.get(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      print('Verificación - Status: ${response.statusCode}');
      print('Verificación - Body: ${response.body}');

      return {
        'success': response.statusCode == 200,
        'status': response.statusCode,
        'message': response.statusCode == 200 ? 'Autenticado' : 'No autenticado'
      };
    } catch (e) {
      print('Error verificando autenticación: $e');
      return {
        'success': false,
        'error': e.toString()
      };
    }
  }
}