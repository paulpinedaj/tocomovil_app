import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'services/register_service.dart';
import 'services/auth_service.dart'; // ¡IMPORTANTE! Agrega esta importación

class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeLogo;
  late Animation<Offset> _slideLogo;

  // Controladores
  final TextEditingController usernameCtrl = TextEditingController();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController phoneCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController pass2Ctrl = TextEditingController();

  String? errorMessage;
  bool _isLoading = false;
  final _storage = FlutterSecureStorage();

  // Para mostrar/ocultar contraseña
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );

    _fadeLogo = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );

    _slideLogo = Tween(
      begin: const Offset(0, 0.20),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    usernameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    passCtrl.dispose();
    pass2Ctrl.dispose();
    super.dispose();
  }

  Future<void> register() async {
    setState(() {
      errorMessage = null;
      _isLoading = true;
    });

    // Validaciones
    if (usernameCtrl.text.isEmpty ||
        emailCtrl.text.isEmpty ||
        phoneCtrl.text.isEmpty ||
        passCtrl.text.isEmpty ||
        pass2Ctrl.text.isEmpty) {
      setState(() {
        errorMessage = "Completa todos los campos.";
        _isLoading = false;
      });
      return;
    }

    if (!RegistroService.validarEmail(emailCtrl.text)) {
      setState(() {
        errorMessage = "Ingresa un email válido.";
        _isLoading = false;
      });
      return;
    }

    if (passCtrl.text != pass2Ctrl.text) {
      setState(() {
        errorMessage = "Las contraseñas no coinciden.";
        _isLoading = false;
      });
      return;
    }

    if (!RegistroService.validarPassword(passCtrl.text)) {
      setState(() {
        errorMessage = "La contraseña debe tener al menos 8 caracteres.";
        _isLoading = false;
      });
      return;
    }

    // Validar teléfono (opcional)
    if (!RegistroService.validarTelefonoChileno(phoneCtrl.text)) {
      setState(() {
        errorMessage = "Ingresa un teléfono chileno válido (ej: 912345678).";
        _isLoading = false;
      });
      return;
    }

    try {
      // Llamar al backend
      final result = await RegistroService.registrar(
        username: usernameCtrl.text,
        email: emailCtrl.text,
        password: passCtrl.text,
        telefono: phoneCtrl.text,
      );

      // Guardar tokens y datos del usuario
      await _storage.write(key: 'access_token', value: result['access']);
      await _storage.write(key: 'refresh_token', value: result['refresh']);
      await _storage.write(key: 'user_id', value: result['user_id'].toString());
      await _storage.write(key: 'username', value: result['username']);
      await _storage.write(key: 'email', value: result['email']);


      await _storage.write(key: 'telefono', value: result['telefono'] ?? '');
      await _storage.write(key: 'tipo_usuario', value: result['tipo_usuario'] ?? 'PASAJERO');
      await _storage.write(key: 'primer_nombre', value: result['primer_nombre'] ?? '');
      await _storage.write(key: 'apellido_paterno', value: result['apellido_paterno'] ?? '');


      // Mostrar mensaje de éxito
      setState(() {
        errorMessage = "¡Cuenta creada con éxito!";
      });

      // Redirigir al home después de 2 segundos
      await Future.delayed(const Duration(seconds: 2));

      if (mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      setState(() {
        errorMessage = "Error: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Crear cuenta"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 10),

            // LOGO
            FadeTransition(
              opacity: _fadeLogo,
              child: SlideTransition(
                position: _slideLogo,
                child: SvgPicture.asset(
                  "assets/logo-tocomovil-n.svg",
                  width: 180,
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Text(
              "Regístrate",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            // USERNAME
            TextField(
              controller: usernameCtrl,
              decoration: InputDecoration(
                labelText: "Nombre de usuario",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.person),
              ),
            ),

            const SizedBox(height: 20),

            // EMAIL
            TextField(
              controller: emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                labelText: "Correo electrónico",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.email),
              ),
            ),

            const SizedBox(height: 20),

            // TELEFONO
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: "Teléfono (ej: 912345678)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.phone),
              ),
            ),

            const SizedBox(height: 20),

            // PASSWORD
            TextField(
              controller: passCtrl,
              obscureText: !_showPassword,
              decoration: InputDecoration(
                labelText: "Contraseña (mínimo 8 caracteres)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showPassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _showPassword = !_showPassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // REPEAT PASSWORD
            TextField(
              controller: pass2Ctrl,
              obscureText: !_showConfirmPassword,
              decoration: InputDecoration(
                labelText: "Repetir contraseña",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.lock),
                suffixIcon: IconButton(
                  icon: Icon(
                    _showConfirmPassword
                        ? Icons.visibility
                        : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      _showConfirmPassword = !_showConfirmPassword;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            // TÉRMINOS Y CONDICIONES
            Row(
              children: [
                Checkbox(
                  value: true, // Cambiar esto si quieres que marquen
                  onChanged: (value) {},
                ),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Colors.black54),
                      children: [
                        TextSpan(text: "Acepto los "),
                        TextSpan(
                          text: "términos y condiciones",
                          style: TextStyle(
                            color: Color(0xFFF40616),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(text: " y la "),
                        TextSpan(
                          text: "política de privacidad",
                          style: TextStyle(
                            color: Color(0xFFF40616),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // ERROR/SUCCESS MESSAGE
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: errorMessage!.contains("éxito")
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: errorMessage!.contains("éxito")
                        ? Colors.green.shade200
                        : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      errorMessage!.contains("éxito")
                          ? Icons.check_circle
                          : Icons.error,
                      color: errorMessage!.contains("éxito")
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        errorMessage!,
                        style: TextStyle(
                          color: errorMessage!.contains("éxito")
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 30),

            // BOTÓN REGISTRO
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF40616),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
                onPressed: _isLoading ? null : register,
                child: _isLoading
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : const Text(
                  "Registrarme",
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ENLACE A LOGIN
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("¿Ya tienes cuenta? "),
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Inicia sesión",
                    style: TextStyle(
                      color: Color(0xFFF40616),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}