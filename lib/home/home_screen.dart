// home_screen.dart
import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../profile/profile_screen.dart'; // Asegúrate de tener esta pantalla
import '../viajes/lista_viajes_screen.dart'; // Agrega este import
import '../viajes/solicitar_viaje_screen.dart'; // Agrega este import

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Lista de pantallas/pestañas - Solo Inicio y Perfil
  final List<Widget> _widgetOptions = [
    const HomeContent(), // Pantalla principal
    const ProfileScreen(), // Pantalla de perfil
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _selectedIndex == 0
          ? AppBar(
        title: const Text('Tocomóvil'),
        backgroundColor: const Color(0xFFF40616),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // Navegar a notificaciones
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      )
          : null, // ProfileScreen tendrá su propio AppBar
      body: _widgetOptions.elementAt(_selectedIndex),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFF40616),
        onTap: _onItemTapped,
      ),
    );
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
          (route) => false,
    );
  }
}

// Contenido de la pantalla principal
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner de bienvenida
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF40616),
                  Color(0xFFFC4C4C),
                ],
              ),
              borderRadius: BorderRadius.circular(15),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FutureBuilder<String?>(
                  future: AuthService.getStoredValue('username'),
                  builder: (context, snapshot) {
                    final username = snapshot.data ?? 'Usuario';
                    return Text(
                      '¡Bienvenido, $username! 👋',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tocomóvil tu app de transporte confiable',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Acciones rápidas
          const Text(
            '¿Qué quieres hacer hoy?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          // Botón para ver viajes
          SizedBox(
            width: double.infinity,
            child: _buildActionButton(
              icon: Icons.list,
              label: 'Mis Viajes',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ListaViajesScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Botón para nuevo viaje
          SizedBox(
            width: double.infinity,
            child: _buildActionButton(
              icon: Icons.add_location,
              label: 'Nuevo Viaje',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SolicitarViajeScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 30),

          // Estado del viaje actual (si aplica)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.car_rental,
                  size: 40,
                  color: Colors.blue,
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No tienes viajes activos',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        '¿Listo para un nuevo viaje?',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SolicitarViajeScreen(),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFF40616),
                          minimumSize: const Size(double.infinity, 40),
                        ),
                        child: const Text(
                          'Solicitar Viaje',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          // Información rápida
          const Text(
            'Tu información',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  _buildInfoItem(
                    icon: Icons.email,
                    label: 'Email',
                    valueFuture: AuthService.getStoredValue('email'),
                  ),
                  const Divider(),
                  _buildInfoItem(
                    icon: Icons.phone,
                    label: 'Teléfono',
                    valueFuture: AuthService.getStoredValue('telefono'),
                  ),
                  const Divider(),
                  _buildInfoItem(
                    icon: Icons.person,
                    label: 'Tipo de usuario',
                    valueFuture: AuthService.getStoredValue('tipo_usuario'),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          // Acciones adicionales
          const Text(
            'Más opciones',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            children: [
              _buildServiceCard(
                icon: Icons.history,
                title: 'Historial',
                color: Colors.green,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ListaViajesScreen(
                        tipoUsuario: 'pasajero',
                      ),
                    ),
                  );
                },
              ),
              _buildServiceCard(
                icon: Icons.payment,
                title: 'Pagos',
                color: Colors.orange,
                onTap: () {
                  // Navegar a pagos
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Funcionalidad en desarrollo'),
                    ),
                  );
                },
              ),
              _buildServiceCard(
                icon: Icons.settings,
                title: 'Ajustes',
                color: Colors.purple,
                onTap: () {
                  // Navegar a ajustes
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Funcionalidad en desarrollo'),
                    ),
                  );
                },
              ),
              _buildServiceCard(
                icon: Icons.help,
                title: 'Ayuda',
                color: Colors.blue,
                onTap: () {
                  // Navegar a ayuda
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Funcionalidad en desarrollo'),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFFF40616),
        minimumSize: const Size(double.infinity, 100),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: Colors.grey.shade300),
        ),
        padding: const EdgeInsets.all(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30),
          const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required Future<String?> valueFuture,
  }) {
    return FutureBuilder<String?>(
      future: valueFuture,
      builder: (context, snapshot) {
        final value = snapshot.data ?? 'No disponible';
        return Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildServiceCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: color,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}