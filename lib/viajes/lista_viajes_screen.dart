// lib/screens/viajes/lista_viajes_screen.dart
import 'package:flutter/material.dart';
import '../../models/viaje_model.dart';
import '../../services/viaje_service.dart';
import '../../services/auth_service.dart';
import 'solicitar_viaje_screen.dart';

class ListaViajesScreen extends StatefulWidget {
  final String? tipoUsuario; // 'pasajero' o 'conductor'

  const ListaViajesScreen({super.key, this.tipoUsuario});

  @override
  State<ListaViajesScreen> createState() => _ListaViajesScreenState();
}

class _ListaViajesScreenState extends State<ListaViajesScreen> {
  List<Viaje> _viajes = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cargarViajes();
  }

  Future<void> _cargarViajes() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final viajes = await ViajeService.obtenerViajes(tipo: widget.tipoUsuario);
      setState(() {
        _viajes = viajes;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error al cargar viajes: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _refrescar() async {
    await _cargarViajes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Viajes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refrescar,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
          ? Center(child: Text(_errorMessage!))
          : _viajes.isEmpty
          ? const Center(
        child: Text('No tienes viajes aún'),
      )
          : RefreshIndicator(
        onRefresh: _refrescar,
        child: ListView.builder(
          itemCount: _viajes.length,
          itemBuilder: (context, index) {
            final viaje = _viajes[index];
            return _ViajeCard(viaje: viaje);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const SolicitarViajeScreen(),
            ),
          );
        },
        backgroundColor: const Color(0xFFF40616),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}

class _ViajeCard extends StatelessWidget {
  final Viaje viaje;

  const _ViajeCard({required this.viaje});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(
                  backgroundColor: viaje.estadoColor.withOpacity(0.2),
                  label: Text(
                    viaje.estadoTexto,
                    style: TextStyle(
                      color: viaje.estadoColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  viaje.tarifaFormateada, // Usando el nuevo método
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Origen
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.green, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    viaje.origenDireccion,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            // Destino
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    viaje.destinoDireccion,
                    style: const TextStyle(fontSize: 14),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Información adicional
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  viaje.metodoPagoTexto,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  _formatearFecha(viaje.creado ?? DateTime.now()), // Solución aquí
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            // Acciones según estado
            if (viaje.puedeCancelar)
              Column(
                children: [
                  ElevatedButton(
                    onPressed: () {
                      if (viaje.id != null) {
                        _mostrarDialogoCancelar(context, viaje.id!);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      minimumSize: const Size(double.infinity, 40),
                    ),
                    child: const Text('Cancelar Viaje'),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            if (viaje.puedeCalificar)
              ElevatedButton(
                onPressed: () {
                  if (viaje.id != null) {
                    _mostrarDialogoCalificar(context, viaje);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  minimumSize: const Size(double.infinity, 40),
                ),
                child: const Text('Calificar Viaje'),
              ),
          ],
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year} ${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  void _mostrarDialogoCancelar(BuildContext context, int viajeId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Viaje'),
        content: const Text('¿Estás seguro de que quieres cancelar este viaje?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ViajeService.cancelarViaje(viajeId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Viaje cancelado'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoCalificar(BuildContext context, Viaje viaje) {
    int calificacion = 5;
    final TextEditingController comentarioController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: const Text('Calificar Viaje'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('¿Cómo calificarías este viaje?'),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return IconButton(
                        icon: Icon(
                          index < calificacion
                              ? Icons.star
                              : Icons.star_border,
                          color: Colors.amber,
                          size: 30,
                        ),
                        onPressed: () {
                          setState(() {
                            calificacion = index + 1;
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: comentarioController,
                    decoration: const InputDecoration(
                      labelText: 'Comentario (opcional)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () async {
                  Navigator.pop(context);
                  try {
                    await ViajeService.calificarViaje(
                      viaje.id!,
                      calificacion,
                      comentarios: comentarioController.text.isNotEmpty
                          ? comentarioController.text
                          : null,
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Calificación enviada'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                child: const Text('Enviar'),
              ),
            ],
          );
        },
      ),
    );
  }
}