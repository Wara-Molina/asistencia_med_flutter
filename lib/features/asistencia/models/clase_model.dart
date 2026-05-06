// lib/features/asistencia/models/clase_model.dart

class ClaseModel {

  final int id;

  final String nombre;

  final String fecha;

  final String horaInicio;

  final String horaFin;

  final int perimetroId;

  final String perimetroNombre;

  final int toleranciaMinutos;

  final String estadoAsistencia;

  // ─────────────────────────────────────────────
  // PERÍMETRO
  // ─────────────────────────────────────────────

  final double? perimetroLat;

  final double? perimetroLng;

  final double? perimetroRadio;

  final String? tipoPerimetro;

  final List<List<double>>? poligono;

  // ─────────────────────────────────────────────
  // CONFIGURACIÓN SESIÓN
  // ─────────────────────────────────────────────

  final int intervaloHeartbeatSegundos;

  final int umbralAprobacion;

  final bool requiereBiometria;

  // ─────────────────────────────────────────────
  // ESTADO
  // ─────────────────────────────────────────────

  final bool activa;

  ClaseModel({

    required this.id,

    required this.nombre,

    required this.fecha,

    required this.horaInicio,

    required this.horaFin,

    required this.perimetroId,

    required this.perimetroNombre,

    required this.toleranciaMinutos,

    required this.estadoAsistencia,

    this.perimetroLat,

    this.perimetroLng,

    this.perimetroRadio,

    this.tipoPerimetro,

    this.poligono,

    this.intervaloHeartbeatSegundos = 60,

    this.umbralAprobacion = 80,

    this.requiereBiometria = true,

    this.activa = true,
  });

  // ─────────────────────────────────────────────
  // FROM JSON
  // ─────────────────────────────────────────────

  factory ClaseModel.fromJson(
    Map<String, dynamic> json,
  ) {

    return ClaseModel(

      id: json['id'],

      nombre: json['nombre'] ?? '',

      fecha: json['fecha'] ?? '',

      horaInicio:
          json['hora_inicio'] ?? '',

      horaFin:
          json['hora_fin'] ?? '',

      perimetroId:
          json['perimetro_id'] ?? 0,

      perimetroNombre:
          json['perimetro_nombre'] ?? '',

      toleranciaMinutos:
          json['tolerancia_entrada_minutos']
              ?? json['tolerancia_minutos']
              ?? 10,

      estadoAsistencia:
          json['estado_asistencia']
              ?? 'pendiente',

      perimetroLat:
          (json['perimetro_lat'] as num?)
              ?.toDouble(),

      perimetroLng:
          (json['perimetro_lng'] as num?)
              ?.toDouble(),

      perimetroRadio:
          (json['perimetro_radio'] as num?)
              ?.toDouble(),

      tipoPerimetro:
          json['tipo_perimetro'],

      poligono:
          _parsePoligono(
            json['poligono_coordenadas'],
          ),

      intervaloHeartbeatSegundos:
          json['intervalo_heartbeat_segundos']
              ?? 60,

      umbralAprobacion:
          json['umbral_aprobacion_porcentaje']
              ?? 80,

      requiereBiometria:
          json['requiere_biometria']
              ?? true,

      activa:
          json['activo']
              ?? true,
    );
  }

  // ─────────────────────────────────────────────
  // PARSE POLÍGONO
  // ─────────────────────────────────────────────

  static List<List<double>>?
      _parsePoligono(dynamic value) {

    if (value == null) return null;

    try {

      return (value as List)
          .map<List<double>>((p) {

        return [

          (p[0] as num).toDouble(),

          (p[1] as num).toDouble(),
        ];
      }).toList();

    } catch (_) {

      return null;
    }
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  bool get usaPoligono {

    return tipoPerimetro == 'poligono'
        && poligono != null
        && poligono!.isNotEmpty;
  }

  bool get usaCirculo {

    return tipoPerimetro == 'circulo';
  }

  bool get pendiente {

    return estadoAsistencia == 'pendiente';
  }

  bool get presente {

    return estadoAsistencia == 'presente';
  }

  bool get ausente {

    return estadoAsistencia == 'ausente';
  }

  // ─────────────────────────────────────────────
  // TO JSON
  // ─────────────────────────────────────────────

  Map<String, dynamic> toJson() {

    return {

      'id': id,

      'nombre': nombre,

      'fecha': fecha,

      'hora_inicio': horaInicio,

      'hora_fin': horaFin,

      'perimetro_id': perimetroId,

      'perimetro_nombre': perimetroNombre,

      'tolerancia_entrada_minutos':
          toleranciaMinutos,

      'estado_asistencia':
          estadoAsistencia,

      'perimetro_lat':
          perimetroLat,

      'perimetro_lng':
          perimetroLng,

      'perimetro_radio':
          perimetroRadio,

      'tipo_perimetro':
          tipoPerimetro,

      'poligono_coordenadas':
          poligono,

      'intervalo_heartbeat_segundos':
          intervaloHeartbeatSegundos,

      'umbral_aprobacion_porcentaje':
          umbralAprobacion,

      'requiere_biometria':
          requiereBiometria,

      'activo':
          activa,
    };
  }
}