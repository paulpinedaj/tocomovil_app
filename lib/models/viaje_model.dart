import 'package:flutter/material.dart';

class Viaje {
  final int? id;
  final int? pasajeroId;
  final int? conductorId;
  final int? vehiculoId;
  final int? tarifaId;
  final String? estado;
  final String metodoPago;
  final String origenDireccion;
  final double? origenLat;
  final double? origenLng;
  final String destinoDireccion;
  final double? destinoLat;
  final double? destinoLng;
  final double? distanciaEstimadoKm;
  final int? duracionEstimadaMin;
  final double? distanciaRealKm;
  final int? duracionRealMin;
  final double? tarifaEstimado;
  final double? tarifaFinal;
  final DateTime? creado;
  final DateTime? aceptadoEn;
  final DateTime? inicioEn;
  final DateTime? finEn;
  final DateTime? canceladoEn;
  final int? calificacionPasajero;
  final int? calificacionConductor;
  final String? comentariosPasajero;
  final String? comentariosConductor;

  Viaje({
    this.id,
    this.pasajeroId,
    this.conductorId,
    this.vehiculoId,
    this.tarifaId,
    this.estado,
    required this.metodoPago,
    required this.origenDireccion,
    this.origenLat,
    this.origenLng,
    required this.destinoDireccion,
    this.destinoLat,
    this.destinoLng,
    this.distanciaEstimadoKm,
    this.duracionEstimadaMin,
    this.distanciaRealKm,
    this.duracionRealMin,
    this.tarifaEstimado,
    this.tarifaFinal,
    this.creado,
    this.aceptadoEn,
    this.inicioEn,
    this.finEn,
    this.canceladoEn,
    this.calificacionPasajero,
    this.calificacionConductor,
    this.comentariosPasajero,
    this.comentariosConductor,
  });

  factory Viaje.fromJson(Map<String, dynamic> json) {
    return Viaje(
      id: json['id'],
      pasajeroId: json['pasajero'],
      conductorId: json['conductor'],
      vehiculoId: json['vehiculo'],
      tarifaId: json['tarifa'],
      estado: json['estado'] ?? 'SOLICITADO',
      metodoPago: json['metodo_pago'],
      origenDireccion: json['origen_direccion'],
      origenLat: json['origen_lat'] != null ? double.tryParse(json['origen_lat'].toString()) : null,
      origenLng: json['origen_lng'] != null ? double.tryParse(json['origen_lng'].toString()) : null,
      destinoDireccion: json['destino_direccion'],
      destinoLat: json['destino_lat'] != null ? double.tryParse(json['destino_lat'].toString()) : null,
      destinoLng: json['destino_lng'] != null ? double.tryParse(json['destino_lng'].toString()) : null,
      distanciaEstimadoKm: json['distancia_estimado_km'] != null
          ? double.tryParse(json['distancia_estimado_km'].toString())
          : null,
      duracionEstimadaMin: json['duracion_estimada_min'],
      distanciaRealKm: json['distancia_real_km'] != null
          ? double.tryParse(json['distancia_real_km'].toString())
          : null,
      duracionRealMin: json['duracion_real_min'],
      tarifaEstimado: json['tarifa_estimado'] != null
          ? double.tryParse(json['tarifa_estimado'].toString())
          : null,
      tarifaFinal: json['tarifa_final'] != null
          ? double.tryParse(json['tarifa_final'].toString())
          : null,
      creado: json['creado'] != null ? DateTime.parse(json['creado']) : DateTime.now(),
      aceptadoEn: json['aceptado_en'] != null
          ? DateTime.parse(json['aceptado_en'])
          : null,
      inicioEn: json['inicio_en'] != null
          ? DateTime.parse(json['inicio_en'])
          : null,
      finEn: json['fin_en'] != null
          ? DateTime.parse(json['fin_en'])
          : null,
      canceladoEn: json['cancelado_en'] != null
          ? DateTime.parse(json['cancelado_en'])
          : null,
      calificacionPasajero: json['calificacion_pasajero'],
      calificacionConductor: json['calificacion_conductor'],
      comentariosPasajero: json['comentarios_pasajero'],
      comentariosConductor: json['comentarios_conductor'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'estado': estado ?? 'SOLICITADO',
      'metodo_pago': metodoPago,
      'origen_direccion': origenDireccion,
      if (origenLat != null) 'origen_lat': origenLat,
      if (origenLng != null) 'origen_lng': origenLng,
      'destino_direccion': destinoDireccion,
      if (destinoLat != null) 'destino_lat': destinoLat,
      if (destinoLng != null) 'destino_lng': destinoLng,
      if (distanciaEstimadoKm != null) 'distancia_estimado_km': distanciaEstimadoKm,
      if (duracionEstimadaMin != null) 'duracion_estimada_min': duracionEstimadaMin,
      if (tarifaEstimado != null) 'tarifa_estimado': tarifaEstimado,
    };
  }

  // Métodos de ayuda
  String get estadoTexto {
    final currentEstado = estado ?? 'SOLICITADO'; // Valor por defecto
    switch (currentEstado) {
      case 'SOLICITADO':
        return 'Solicitado';
      case 'ACEPTADO':
        return 'Aceptado';
      case 'EN_CAMINO':
        return 'Conductor en camino';
      case 'EN_CURSO':
        return 'En curso';
      case 'FINALIZADO':
        return 'Finalizado';
      case 'CANCELADO':
        return 'Cancelado';
      default:
        return currentEstado; // Ya no es null
    }
  }

  String get metodoPagoTexto {
    switch (metodoPago) {
      case 'EFECTIVO':
        return 'Efectivo';
      case 'TARJETA':
        return 'Tarjeta';
      case 'APP':
        return 'App/Billetera';
      default:
        return metodoPago;
    }
  }

  Color get estadoColor {
    final currentEstado = estado ?? 'SOLICITADO'; // Valor por defecto
    switch (currentEstado) {
      case 'SOLICITADO':
        return Colors.orange;
      case 'ACEPTADO':
        return Colors.blue;
      case 'EN_CAMINO':
        return Colors.lightBlue;
      case 'EN_CURSO':
        return Colors.green;
      case 'FINALIZADO':
        return Colors.grey;
      case 'CANCELADO':
        return Colors.red;
      default:
        return Colors.black;
    }
  }

  bool get puedeCancelar {
    final currentEstado = estado ?? 'SOLICITADO';
    return currentEstado == 'SOLICITADO' || currentEstado == 'ACEPTADO';
  }

  bool get puedeCalificar {
    final currentEstado = estado ?? 'SOLICITADO';
    return currentEstado == 'FINALIZADO';
  }

  // Métodos adicionales útiles
  String get fechaFormateada {
    final fecha = creado ?? DateTime.now();
    return '${fecha.day.toString().padLeft(2, '0')}/${fecha.month.toString().padLeft(2, '0')}/${fecha.year}';
  }

  String get horaFormateada {
    final fecha = creado ?? DateTime.now();
    return '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}';
  }

  double? get tarifaMostrada {
    return tarifaFinal ?? tarifaEstimado;
  }

  String get tarifaFormateada {
    final tarifa = tarifaMostrada;
    return tarifa != null ? 'S/. ${tarifa.toStringAsFixed(2)}' : '--';
  }

  bool get estaActivo {
    final currentEstado = estado ?? 'SOLICITADO';
    return currentEstado == 'SOLICITADO' ||
        currentEstado == 'ACEPTADO' ||
        currentEstado == 'EN_CAMINO' ||
        currentEstado == 'EN_CURSO';
  }

  String get estadoConEmoji {
    final currentEstado = estado ?? 'SOLICITADO';
    switch (currentEstado) {
      case 'SOLICITADO':
        return '🟡 Solicitado';
      case 'ACEPTADO':
        return '🔵 Aceptado';
      case 'EN_CAMINO':
        return '🚗 En camino';
      case 'EN_CURSO':
        return '✅ En curso';
      case 'FINALIZADO':
        return '✅ Finalizado';
      case 'CANCELADO':
        return '❌ Cancelado';
      default:
        return currentEstado;
    }
  }

  // Para mostrar en la UI
  Map<String, dynamic> toDisplayMap() {
    return {
      'id': id,
      'estado': estadoTexto,
      'estadoColor': estadoColor.value.toRadixString(16),
      'origen': origenDireccion,
      'destino': destinoDireccion,
      'tarifa': tarifaFormateada,
      'metodo_pago': metodoPagoTexto,
      'fecha': fechaFormateada,
      'hora': horaFormateada,
      'activo': estaActivo,
    };
  }
}