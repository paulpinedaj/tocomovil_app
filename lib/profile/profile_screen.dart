import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'package:flutter/services.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, String?> userData = {};
  bool isLoading = true;
  bool isEditing = false;

  // Controladores SEPARADOS para cada campo
  final TextEditingController _primerNombreController = TextEditingController();
  final TextEditingController _segundoNombreController = TextEditingController();
  final TextEditingController _apellidoPaternoController = TextEditingController();
  final TextEditingController _apellidoMaternoController = TextEditingController();
  final TextEditingController _rutController = TextEditingController();
  final TextEditingController _fechaNacimientoController = TextEditingController();
  final TextEditingController _edadController = TextEditingController();
  final TextEditingController _nacionalidadController = TextEditingController();
  final TextEditingController _direccionController = TextEditingController();
  final TextEditingController _numeroController = TextEditingController();
  final TextEditingController _comunaController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Para el selector de género - VALOR INICIAL CORRECTO
  String? _selectedGenero;

  // Para el selector de fecha
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final data = await AuthService.getUserData();
      setState(() {
        userData = data;
        isLoading = false;

        // Inicializar controladores con datos SEPARADOS
        _primerNombreController.text = data['primer_nombre'] ?? '';
        _segundoNombreController.text = data['segundo_nombre'] ?? '';
        _apellidoPaternoController.text = data['apellido_paterno'] ?? '';
        _apellidoMaternoController.text = data['apellido_materno'] ?? '';
        _rutController.text = data['rut'] ?? '';
        _fechaNacimientoController.text = data['fecha_nacimiento'] ?? '';
        _edadController.text = data['edad']?.toString() ?? '';
        _nacionalidadController.text = data['nacionalidad'] ?? '';

        // CORRECCIÓN: Manejar null/empty para género
        final generoFromData = data['genero'];
        if (generoFromData == 'M' || generoFromData == 'F' || generoFromData == 'O') {
          _selectedGenero = generoFromData;
        } else {
          _selectedGenero = null; // O 'M' como valor por defecto
        }

        _direccionController.text = data['direccion'] ?? '';
        _numeroController.text = data['numero'] ?? '';
        _comunaController.text = data['comuna'] ?? '';
        _telefonoController.text = data['telefono'] ?? '';
        _emailController.text = data['email'] ?? '';

        // Cargar fecha si existe
        _loadExistingDate();
      });
    } catch (e) {
      print('Error al cargar datos: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _loadExistingDate() async {
    // Si ya hay una fecha guardada, cargarla
    if (userData['fecha_nacimiento'] != null && userData['fecha_nacimiento']!.isNotEmpty) {
      try {
        // Formato DD/MM/AAAA
        final parts = userData['fecha_nacimiento']!.split('/');
        if (parts.length == 3) {
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          _selectedDate = DateTime(year, month, day);
        }
      } catch (e) {
        print('Error al cargar fecha: $e');
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    // Usar DatePicker con tema español personalizado
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      // Configuración para español
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFF40616), // Color de los botones
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFF40616), // Color del texto
              ),
            ),
          ),
          child: Localizations.override(
            context: context,
            locale: const Locale('es'),
            child: child!,
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        // Formatear fecha chilena DD/MM/AAAA
        _fechaNacimientoController.text =
        "${picked.day.toString().padLeft(2, '0')}/"
            "${picked.month.toString().padLeft(2, '0')}/"
            "${picked.year}";

        // Calcular edad
        final now = DateTime.now();
        int edad = now.year - picked.year;
        if (now.month < picked.month ||
            (now.month == picked.month && now.day < picked.day)) {
          edad--;
        }
        _edadController.text = edad.toString();
      });
    }
  }

  Future<void> _saveProfile() async {
    // Validar campos requeridos
    if (_telefonoController.text.isEmpty) {
      _showErrorSnackBar('El teléfono es obligatorio');
      return;
    }

    // Validar que el teléfono tenga exactamente 9 dígitos
    final telefono = _telefonoController.text.replaceAll(RegExp(r'[^\d]'), '');
    if (telefono.length != 9) {
      _showErrorSnackBar('El teléfono debe tener 9 dígitos');
      return;
    }

    if (_emailController.text.isEmpty) {
      _showErrorSnackBar('El email es obligatorio');
      return;
    }

    // Validar email
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
        .hasMatch(_emailController.text)) {
      _showErrorSnackBar('Ingresa un email válido');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Preparar datos para enviar
      final datosActualizar = {
        'primer_nombre': _primerNombreController.text,
        'segundo_nombre': _segundoNombreController.text,
        'apellido_paterno': _apellidoPaternoController.text,
        'apellido_materno': _apellidoMaternoController.text,
        'rut': _rutController.text,
        'fecha_nacimiento': _fechaNacimientoController.text,
        'edad': _edadController.text.isNotEmpty ? int.tryParse(_edadController.text) : null,
        'nacionalidad': _nacionalidadController.text,
        'genero': _selectedGenero,
        'direccion': _direccionController.text,
        'numero': _numeroController.text,
        'comuna': _comunaController.text,
        'telefono': telefono, // Usar el teléfono limpio (solo dígitos)
        'email': _emailController.text,
      };

      print('Datos a enviar: $datosActualizar');

      // Llamar a la API para actualizar
      final result = await AuthService.actualizarPerfil(datosActualizar);

      if (result['success'] == true) {
        // Recargar datos desde el backend
        await _refreshProfile();

        setState(() {
          isEditing = false;
        });

        _showSuccessSnackBar(result['message'] ?? 'Perfil actualizado correctamente');
      } else {
        _showErrorSnackBar(result['error'] ?? 'Error al guardar');
      }
    } catch (e) {
      print('Error en saveProfile: $e');
      _showErrorSnackBar('Error: ${e.toString()}');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _refreshProfile() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Forzar actualización desde el backend
      final result = await AuthService.obtenerPerfilCompleto();

      if (result['success'] == true) {
        await _loadUserData();
        _showSuccessSnackBar('Datos actualizados correctamente');
      } else {
        _showErrorSnackBar(result['error'] ?? 'Error al actualizar datos');
      }
    } catch (e) {
      print('Error en refreshProfile: $e');
      _showErrorSnackBar('Error de conexión: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    await AuthService.logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/login',
          (route) => false,
    );
  }

  String _getNombreCompleto() {
    final nombre = userData['primer_nombre'] ?? '';
    final apellido = userData['apellido_paterno'] ?? '';

    if (nombre.isNotEmpty && apellido.isNotEmpty) {
      return '$nombre $apellido';
    } else if (nombre.isNotEmpty) {
      return nombre;
    } else {
      return userData['username'] ?? 'Usuario';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Perfil'),
        actions: [
          if (!isEditing) ...[
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _refreshProfile,
              tooltip: 'Actualizar datos',
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  isEditing = true;
                });
              },
              tooltip: 'Editar perfil',
            ),
          ],
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Avatar y banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    const Color(0xFFF40616),
                    const Color(0xFFF40616).withOpacity(0.8),
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white,
                    child: Icon(
                      Icons.person,
                      size: 50,
                      color: Color(0xFFF40616),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    _getNombreCompleto(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    userData['email'] ?? '',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // Información del perfil
            Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    if (isEditing) _buildEditForm(),
                    if (!isEditing) _buildViewMode(),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // Botones de acción
            if (isEditing)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          isEditing = false;
                          _loadUserData(); // Recargar datos originales
                        });
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: const Text('Cancelar'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFF40616),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      child: isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text('Guardar'),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  _buildActionButton(
                    icon: Icons.refresh,
                    label: 'Actualizar datos',
                    onPressed: _refreshProfile,
                  ),
                  const SizedBox(height: 10),
                  _buildActionButton(
                    icon: Icons.history,
                    label: 'Historial de viajes',
                    onPressed: () {
                      Navigator.pushNamed(context, '/viajes');
                    },
                  ),
                ],
              ),

            const SizedBox(height: 30),

            // Información adicional (solo en modo visualización)
            if (!isEditing && _hasAdditionalInfo())
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Información adicional',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 15),
                      if (userData['rut']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'RUT',
                          userData['rut']!,
                          Icons.badge,
                        ),
                      if (userData['direccion']?.isNotEmpty == true ||
                          userData['numero']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'Dirección',
                          '${userData['direccion'] ?? ''} ${userData['numero'] ?? ''}',
                          Icons.location_on,
                        ),
                      if (userData['comuna']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'Comuna',
                          userData['comuna']!,
                          Icons.location_city,
                        ),
                      if (userData['nacionalidad']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'Nacionalidad',
                          userData['nacionalidad']!,
                          Icons.flag,
                        ),
                      if (userData['fecha_nacimiento']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'Fecha de nacimiento',
                          userData['fecha_nacimiento']!,
                          Icons.cake,
                        ),
                      if (userData['genero']?.isNotEmpty == true)
                        _buildAdditionalInfoItem(
                          'Género',
                          _getGeneroText(userData['genero']),
                          Icons.person_outline,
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

  Widget _buildEditForm() {
    return Column(
      children: [
        // NOMBRES Y APELLIDOS (4 campos separados)
        Row(
          children: [
            Expanded(
              child: _buildTextFieldWithLabel(
                'Primer Nombre',
                _primerNombreController,
                Icons.person,
                optional: true, // Hacerlo opcional
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextFieldWithLabel(
                'Segundo Nombre',
                _segundoNombreController,
                Icons.person_outline,
                optional: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildTextFieldWithLabel(
                'Apellido Paterno',
                _apellidoPaternoController,
                Icons.family_restroom,
                optional: true, // Hacerlo opcional
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextFieldWithLabel(
                'Apellido Materno',
                _apellidoMaternoController,
                Icons.family_restroom_outlined,
                optional: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // RUT
        _buildTextFieldWithLabel(
          'RUT',
          _rutController,
          Icons.badge,
          optional: true,
          hintText: '12.345.678-9',
        ),
        const SizedBox(height: 15),

        // FECHA DE NACIMIENTO Y EDAD
        Row(
          children: [
            Expanded(
              flex: 2,
              child: GestureDetector(
                onTap: () => _selectDate(context),
                child: AbsorbPointer(
                  child: _buildTextFieldWithLabel(
                    'Fecha de Nacimiento',
                    _fechaNacimientoController,
                    Icons.calendar_today,
                    optional: true,
                    hintText: 'DD/MM/AAAA',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.calendar_today),
                      onPressed: () => _selectDate(context),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextFieldWithLabel(
                'Edad',
                _edadController,
                Icons.numbers,
                optional: true,
                readOnly: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // GÉNERO - CORREGIDO
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.person_outline, size: 20, color: Colors.grey),
                SizedBox(width: 8),
                Text(
                  'Género (opcional)',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 5),
            DropdownButtonFormField<String>(
              value: _selectedGenero,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 16,
                ),
                hintText: 'Seleccionar género',
              ),
              items: const [
                DropdownMenuItem<String>(
                  value: 'M',
                  child: Text('Masculino'),
                ),
                DropdownMenuItem<String>(
                  value: 'F',
                  child: Text('Femenino'),
                ),
                DropdownMenuItem<String>(
                  value: 'O',
                  child: Text('Otro'),
                ),
              ],
              onChanged: (String? value) {
                setState(() {
                  _selectedGenero = value;
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 15),

        // NACIONALIDAD
        _buildTextFieldWithLabel(
          'Nacionalidad',
          _nacionalidadController,
          Icons.flag,
          optional: true,
          hintText: 'Ej: Chilena',
        ),
        const SizedBox(height: 15),

        // DIRECCIÓN
        _buildTextFieldWithLabel(
          'Dirección',
          _direccionController,
          Icons.location_on,
          optional: true,
          hintText: 'Calle, Avenida, etc.',
        ),
        const SizedBox(height: 15),

        // NÚMERO Y COMUNA
        Row(
          children: [
            Expanded(
              child: _buildTextFieldWithLabel(
                'Número',
                _numeroController,
                Icons.numbers,
                optional: true,
                hintText: '123',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextFieldWithLabel(
                'Comuna',
                _comunaController,
                Icons.location_city,
                optional: true,
                hintText: 'Ej: Lanco',
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // TELÉFONO Y EMAIL
        Row(
          children: [
            Expanded(
              child: _buildTextFieldWithLabel(
                'Teléfono *',
                _telefonoController,
                Icons.phone,
                keyboardType: TextInputType.phone,
                maxLength: 9, // LIMITAR A 9 DÍGITOS
                inputFormatters: [FilteringTextInputFormatter.digitsOnly], // Solo números
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildTextFieldWithLabel(
                'Email *',
                _emailController,
                Icons.email,
                keyboardType: TextInputType.emailAddress,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),

        // ESTADO DE VERIFICACIÓN (solo lectura)
        _buildProfileItem(
          icon: Icons.verified,
          title: 'Estado de verificación',
          value: Row(
            children: [
              Icon(
                _getEstadoVerificacionIcon(userData['estado_verificacion']),
                color: _getEstadoVerificacionColor(userData['estado_verificacion']),
              ),
              const SizedBox(width: 8),
              Text(
                _getEstadoVerificacionText(userData['estado_verificacion']),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _getEstadoVerificacionColor(userData['estado_verificacion']),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildViewMode() {
    return Column(
      children: [
        // NOMBRES Y APELLIDOS SEPARADOS
        if (userData['primer_nombre']?.isNotEmpty == true)
          _buildProfileItem(
            icon: Icons.person,
            title: 'Primer Nombre',
            value: Text(
              userData['primer_nombre']!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

        if (userData['segundo_nombre']?.isNotEmpty == true) ...[
          const Divider(),
          _buildProfileItem(
            icon: Icons.person_outline,
            title: 'Segundo Nombre',
            value: Text(
              userData['segundo_nombre']!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        if (userData['apellido_paterno']?.isNotEmpty == true) ...[
          const Divider(),
          _buildProfileItem(
            icon: Icons.family_restroom,
            title: 'Apellido Paterno',
            value: Text(
              userData['apellido_paterno']!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        if (userData['apellido_materno']?.isNotEmpty == true) ...[
          const Divider(),
          _buildProfileItem(
            icon: Icons.family_restroom_outlined,
            title: 'Apellido Materno',
            value: Text(
              userData['apellido_materno']!,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],

        const Divider(),
        _buildProfileItem(
          icon: Icons.email,
          title: 'Email',
          value: Text(
            userData['email'] ?? 'No disponible',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const Divider(),
        _buildProfileItem(
          icon: Icons.phone,
          title: 'Teléfono',
          value: Text(
            userData['telefono'] ?? 'No disponible',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        const Divider(),
        _buildProfileItem(
          icon: Icons.category,
          title: 'Tipo de usuario',
          value: Text(
            _getTipoUsuarioText(userData['tipo_usuario']),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _getTipoUsuarioColor(userData['tipo_usuario']),
            ),
          ),
        ),

        const Divider(),
        _buildProfileItem(
          icon: Icons.verified,
          title: 'Estado de verificación',
          value: Row(
            children: [
              Icon(
                _getEstadoVerificacionIcon(userData['estado_verificacion']),
                color: _getEstadoVerificacionColor(userData['estado_verificacion']),
              ),
              const SizedBox(width: 8),
              Text(
                _getEstadoVerificacionText(userData['estado_verificacion']),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: _getEstadoVerificacionColor(userData['estado_verificacion']),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTextFieldWithLabel(
      String label,
      TextEditingController controller,
      IconData icon, {
        bool optional = false,
        bool readOnly = false,
        TextInputType keyboardType = TextInputType.text,
        String hintText = '',
        Widget? suffixIcon,
        int? maxLength,
        List<dynamic>? inputFormatters,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.grey),
            const SizedBox(width: 8),
            Text(
              '$label${optional ? '' : ' *'}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: keyboardType,
          maxLength: maxLength,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 16,
            ),
            suffixIcon: suffixIcon,
            counterText: maxLength != null ? '${controller.text.length}/$maxLength' : null,
          ),
          // Aplicar formateadores si existen
          inputFormatters: inputFormatters?.cast(),
        ),
      ],
    );
  }

  Widget _buildProfileItem({
    required IconData icon,
    required String title,
    required Widget value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFF40616), size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                value,
              ],
            ),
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
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 20),
        ),
        icon: Icon(icon, color: const Color(0xFFF40616)),
        label: Text(
          label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  Widget _buildAdditionalInfoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey),
          const SizedBox(width: 10),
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
      ),
    );
  }

  bool _hasAdditionalInfo() {
    return (userData['rut']?.isNotEmpty == true) ||
        (userData['direccion']?.isNotEmpty == true) ||
        (userData['numero']?.isNotEmpty == true) ||
        (userData['comuna']?.isNotEmpty == true) ||
        (userData['nacionalidad']?.isNotEmpty == true) ||
        (userData['fecha_nacimiento']?.isNotEmpty == true) ||
        (userData['genero']?.isNotEmpty == true);
  }

  String _getGeneroText(String? genero) {
    switch (genero) {
      case 'M': return 'Masculino';
      case 'F': return 'Femenino';
      case 'O': return 'Otro';
      default: return 'No especificado';
    }
  }

  String _getTipoUsuarioText(String? tipo) {
    switch (tipo) {
      case 'CONDUCTOR': return 'Conductor';
      case 'PASAJERO': return 'Pasajero';
      case 'AMBOS': return 'Conductor y Pasajero';
      default: return 'Pasajero';
    }
  }

  Color _getTipoUsuarioColor(String? tipo) {
    switch (tipo) {
      case 'CONDUCTOR': return Colors.blue;
      case 'PASAJERO': return Colors.green;
      case 'AMBOS': return Colors.purple;
      default: return Colors.grey;
    }
  }

  String _getEstadoVerificacionText(String? estado) {
    switch (estado) {
      case 'APROBADO': return 'Verificado ✓';
      case 'EN_REVISION': return 'En revisión ⏳';
      case 'RECHAZADO': return 'Rechazado ✗';
      default: return 'Pendiente';
    }
  }

  IconData _getEstadoVerificacionIcon(String? estado) {
    switch (estado) {
      case 'APROBADO': return Icons.verified;
      case 'EN_REVISION': return Icons.pending;
      case 'RECHAZADO': return Icons.error;
      default: return Icons.pending;
    }
  }

  Color _getEstadoVerificacionColor(String? estado) {
    switch (estado) {
      case 'APROBADO': return Colors.green;
      case 'EN_REVISION': return Colors.orange;
      case 'RECHAZADO': return Colors.red;
      default: return Colors.grey;
    }
  }
}