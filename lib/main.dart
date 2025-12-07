// main.dart - VERSIÓN CON IMPORTS EXPLÍCITOS
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart'; // ¡IMPORT EXPLÍCITO!

import 'services/auth_service.dart';
import 'login_form_screen.dart';
import 'create_account_screen.dart';
import 'home/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Forzar portrait
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TocoMóvil',
      debugShowCheckedModeBanner: false,

      // Tema
      theme: ThemeData(
        primaryColor: const Color(0xFFF40616),
        scaffoldBackgroundColor: Colors.white,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          elevation: 0,
        ),
      ),

      // Localizaciones - CON IMPORTS CORRECTOS
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      supportedLocales: const [
        Locale('es'), // Español
        Locale('en'), // Inglés
      ],

      locale: const Locale('es'), // Español por defecto

      // Home
      home: FutureBuilder<bool>(
        future: AuthService.isAuthenticated(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.data == true ? const HomeScreen() : const LoginFormScreen();
        },
      ),

      // Rutas
      routes: {
        '/home': (context) => const HomeScreen(),
        '/login': (context) => const LoginFormScreen(),
        '/registro': (context) => const CreateAccountScreen(),
      },
    );
  }
}