// lib/screens/viajes/solicitar_viaje_screen.dart
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/viaje_model.dart';
import '../../services/viaje_service.dart';

class SolicitarViajeScreen extends StatefulWidget {
  const SolicitarViajeScreen({super.key});

  @override
  State<SolicitarViajeScreen> createState() => _SolicitarViajeScreenState();
}

class _SolicitarViajeScreenState extends State<SolicitarViajeScreen> {
  final TextEditingController _origenController = TextEditingController();
  final TextEditingController _destinoController = TextEditingController();
  String _metodoPago = 'EFECTIVO';
  bool _isLoading = false;
  bool _isObteniendoUbicacion = false;
  String? _errorMessage;

  double? _origenLat;
  double? _origenLng;
  double? _destinoLat;
  double? _destinoLng;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionActual();
  }

  Future<void> _obtenerUbicacionActual() async {
    setState(() {
      _isObteniendoUbicacion = true;
    });

    try {
      // Solicitar permisos
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _errorMessage = 'Se necesitan permisos de ubicación';
            _isObteniendoUbicacion = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _errorMessage = 'Los permisos de ubicación están denegados permanentemente. Por favor, actívalos en la configuración del dispositivo';
          _isObteniendoUbicacion = false;
        });
        return;
      }

      // Obtener ubicación
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _origenLat = position.latitude;
        _origenLng = position.longitude;
        _origenController.text = 'Mi ubicación actual';
        _isObteniendoUbicacion = false;
      });

    } catch (e) {
      setState(() {
        _errorMessage = 'Error al obtener ubicación: $e';
        _isObteniendoUbicacion = false;
        _origenController.text = 'Mi ubicación actual';
      });
    }
  }

  Future<void> _solicitarViaje() async {
    if (_origenController.text.isEmpty || _destinoController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Por favor completa origen y destino';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final viaje = Viaje(
        estado: 'SOLICITADO',
        metodoPago: _metodoPago,
        origenDireccion: _origenController.text,
        origenLat: _origenLat,
        origenLng: _origenLng,
        destinoDireccion: _destinoController.text,
        destinoLat: _destinoLat,
        destinoLng: _destinoLng,
        creado: DateTime.now(),
      );

      await ViajeService.crearViaje(viaje);

      // Navegar de vuelta con mensaje de éxito
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Viaje solicitado correctamente'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error: $e';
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
      appBar: AppBar(
        title: const Text('Solicitar Viaje'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿A dónde quieres ir?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            // Origen
            Stack(
              children: [
                TextField(
                  controller: _origenController,
                  decoration: InputDecoration(
                    labelText: 'Origen',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    prefixIcon: const Icon(Icons.location_on, color: Colors.green),
                  ),
                ),
                if (_isObteniendoUbicacion)
                  Positioned(
                    right: 10,
                    top: 15,
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 10),

            // Botón para obtener ubicación actual
            if (!_isObteniendoUbicacion)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _obtenerUbicacionActual,
                  icon: const Icon(Icons.my_location, size: 16),
                  label: const Text('Usar mi ubicación actual'),
                ),
              ),

            const SizedBox(height: 10),

            // Destino
            TextField(
              controller: _destinoController,
              decoration: InputDecoration(
                labelText: 'Destino',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                prefixIcon: const Icon(Icons.location_on, color: Colors.red),
              ),
            ),

            const SizedBox(height: 30),

            // Método de pago
            const Text(
              'Método de pago',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: _metodoPago,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'EFECTIVO',
                  child: Text('Efectivo'),
                ),
                DropdownMenuItem(
                  value: 'TARJETA',
                  child: Text('Tarjeta'),
                ),
                DropdownMenuItem(
                  value: 'APP',
                  child: Text('App/Billetera'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  _metodoPago = value!;
                });
              },
            ),

            const SizedBox(height: 30),

            // Mensaje de error
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _errorMessage!.contains('correctamente')
                      ? Colors.green.shade50
                      : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: _errorMessage!.contains('correctamente')
                        ? Colors.green.shade200
                        : Colors.red.shade200,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _errorMessage!.contains('correctamente')
                          ? Icons.check_circle
                          : Icons.error,
                      color: _errorMessage!.contains('correctamente')
                          ? Colors.green
                          : Colors.red,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: _errorMessage!.contains('correctamente')
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 20),

            // Botón solicitar
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _solicitarViaje,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF40616),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  disabledBackgroundColor: Colors.grey.shade300,
                ),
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
                  'Solicitar Viaje',
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Información adicional
            Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Información del viaje',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      '• El conductor será asignado en pocos minutos',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      '• Puedes cancelar el viaje antes de que sea aceptado',
                      style: TextStyle(fontSize: 14),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '• Método de pago seleccionado: ${_metodoPago == 'EFECTIVO' ? 'Efectivo' : _metodoPago == 'TARJETA' ? 'Tarjeta' : 'App/Billetera'}',
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}