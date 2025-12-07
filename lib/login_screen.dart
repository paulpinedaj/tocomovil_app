import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'login_form_screen.dart';
import 'create_account_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;

  late Animation<double> _logoFade;
  late Animation<Offset> _logoSlide;

  late Animation<double> _fade1;
  late Animation<Offset> _slide1;

  late Animation<double> _fade2;
  late Animation<Offset> _slide2;

  late Animation<double> _fade3;
  late Animation<Offset> _slide3;

  late Animation<double> _fade4;
  late Animation<Offset> _slide4;

  late Animation<double> _fadeVersion;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    // LOGO: fade in + slide desde arriba
    _logoFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOut),
    );

    _logoSlide = Tween(
      begin: const Offset(0, -0.4),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
      ),
    );

    // 1️⃣ Título
    _fade1 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 0.55, curve: Curves.easeOut),
    );
    _slide1 = Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(_fade1);

    // 2️⃣ Subtítulo
    _fade2 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.45, 0.70, curve: Curves.easeOut),
    );
    _slide2 = Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(_fade2);

    // 3️⃣ Botón login
    _fade3 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.60, 0.85, curve: Curves.easeOut),
    );
    _slide3 = Tween(begin: const Offset(0, 0.30), end: Offset.zero).animate(_fade3);

    // 4️⃣ Texto "Crear cuenta"
    _fade4 = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.75, 1.00, curve: Curves.easeOut),
    );
    _slide4 = Tween(begin: const Offset(0, 0.30), end: Offset.zero).animate(_fade4);

    // 5️⃣ Versión (aparece al final muy suavemente)
    _fadeVersion = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.90, 1.0, curve: Curves.easeOut),
    );

    // Ejecutar animación
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget animatedItem(Animation<double> fade, Animation<Offset> slide, Widget child) {
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // LOGO ANIMADO (fade + slide desde arriba)
            FadeTransition(
              opacity: _logoFade,
              child: SlideTransition(
                position: _logoSlide,
                child: SvgPicture.asset(
                  "assets/logo-tocomovil-n.svg",
                  width: 190,
                ),
              ),
            ),

            const SizedBox(height: 40),

            animatedItem(
              _fade1,
              _slide1,
              const Text(
                "Bienvenido a Tocomóvil",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 10),

            animatedItem(
              _fade2,
              _slide2,
              const Text(
                "Inicia sesión para continuar",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 40),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: animatedItem(
                _fade3,
                _slide3,
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF40616),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginFormScreen()),
                    );
                  },
                  child: const Text(
                    "Iniciar sesión",
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 15),

            animatedItem(
              _fade4,
              _slide4,
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CreateAccountScreen()),
                  );
                },
                child: const Text(
                  "Crear cuenta",
                  style: TextStyle(
                    color: Color(0xFFF40616),
                    fontSize: 16,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 60),

            // ⭐️ VERSIÓN APP (muy sutil)
            FadeTransition(
              opacity: _fadeVersion,
              child: const Text(
                "v1.0",
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
