// lib/features/asistencia/models/sesion_model.dart

class SesionModel {

  final int id;

  final int? claseId;

  final int? perimetroId;

  final int? userId;

  // ─────────────────────────────────────────────
  // ESTADO
  // ─────────────────────────────────────────────

  final String estado;

  final String resultadoAsistencia;

  // ─────────────────────────────────────────────
  // HEARTBEATS
  // ─────────────────────────────────────────────

  final int heartbeatsRecibidos;

  final int heartbeatsValidos;

  final int heartbeatsInvalidos;

  final int totalHeartbeatsEsperados;

  // ─────────────────────────────────────────────
  // TIEMPOS
  // ─────────────────────────────────────────────

  final int tiempoValidoSegundos;

  final int tiempoFueraPerimetroSegundos;

  // ─────────────────────────────────────────────
  // HORARIOS
  // ─────────────────────────────────────────────

  final String? horaInicioProgramada;

  final String? horaFinProgramada;

  final String? horaEntradaReal;

  final String? horaSalidaReal;

  // ─────────────────────────────────────────────
  // GPS
  // ─────────────────────────────────────────────

  final double? latitudEntrada;

  final double? longitudEntrada;

  final double? precisionEntrada;

  final double? latitudSalida;

  final double? longitudSalida;

  final double? precisionSalida;

  // ─────────────────────────────────────────────
  // CONFIGURACIÓN
  // ─────────────────────────────────────────────

  final int intervaloHeartbeatEsperado;

  final int umbralAprobacion;

  // ─────────────────────────────────────────────
  // OBSERVACIONES
  // ─────────────────────────────────────────────

  final String? observaciones;

  final Map<String, dynamic>? metadata;

  SesionModel({

    required this.id,

    this.claseId,

    this.perimetroId,

    this.userId,

    required this.estado,

    required this.resultadoAsistencia,

    required this.heartbeatsRecibidos,

    required this.heartbeatsValidos,

    required this.heartbeatsInvalidos,

    required this.totalHeartbeatsEsperados,

    required this.tiempoValidoSegundos,

    required this.tiempoFueraPerimetroSegundos,

    this.horaInicioProgramada,

    this.horaFinProgramada,

    this.horaEntradaReal,

    this.horaSalidaReal,

    this.latitudEntrada,

    this.longitudEntrada,

    this.precisionEntrada,

    this.latitudSalida,

    this.longitudSalida,

    this.precisionSalida,

    this.intervaloHeartbeatEsperado = 60,

    this.umbralAprobacion = 80,

    this.observaciones,

    this.metadata,
  });

  // ─────────────────────────────────────────────
  // FROM JSON
  // ─────────────────────────────────────────────

  factory SesionModel.fromJson(
    Map<String, dynamic> json,
  ) {

    return SesionModel(

      id: json['id'],

      claseId:
          json['clase_id'],

      perimetroId:
          json['perimetro_id'],

      userId:
          json['user_id'],

      estado:
          json['estado'] ?? 'pendiente',

      resultadoAsistencia:
          json['resultado_asistencia']
              ?? 'pendiente',

      heartbeatsRecibidos:
          json['heartbeats_recibidos']
              ?? 0,

      heartbeatsValidos:
          json['heartbeats_validos_dentro_perimetro']
              ?? 0,

      heartbeatsInvalidos:
          json['heartbeats_invalidos_fuera_perimetro']
              ?? 0,

      totalHeartbeatsEsperados:
          json['total_heartbeats_esperados']
              ?? 0,

      tiempoValidoSegundos:
          json['tiempo_valido_segundos']
              ?? 0,

      tiempoFueraPerimetroSegundos:
          json['tiempo_fuera_perimetro_segundos']
              ?? 0,

      horaInicioProgramada:
          json['hora_inicio_programada'],

      horaFinProgramada:
          json['hora_fin_programada'],

      horaEntradaReal:
          json['hora_entrada_real'],

      horaSalidaReal:
          json['hora_salida_real'],

      latitudEntrada:
          (json['latitud_entrada'] as num?)
              ?.toDouble(),

      longitudEntrada:
          (json['longitud_entrada'] as num?)
              ?.toDouble(),

      precisionEntrada:
          (json['precision_entrada'] as num?)
              ?.toDouble(),

      latitudSalida:
          (json['latitud_salida'] as num?)
              ?.toDouble(),

      longitudSalida:
          (json['longitud_salida'] as num?)
              ?.toDouble(),

      precisionSalida:
          (json['precision_salida'] as num?)
              ?.toDouble(),

      intervaloHeartbeatEsperado:
          json['intervalo_heartbeat_esperado']
              ?? 60,

      umbralAprobacion:
          json['umbral_aprobacion_porcentaje']
              ?? 80,

      observaciones:
          json['observaciones'],

      metadata:
          json['metadata'] != null
              ? Map<String, dynamic>.from(
                  json['metadata'],
                )
              : null,
    );
  }

  // ─────────────────────────────────────────────
  // HELPERS
  // ─────────────────────────────────────────────

  double get porcentajeCumplimiento {

    if (totalHeartbeatsEsperados <= 0) {
      return 0;
    }

    return (
      heartbeatsValidos /
      totalHeartbeatsEsperados
    ) * 100;
  }

  bool get aprobada {

    return resultadoAsistencia
        == 'aprobada';
  }

  bool get rechazada {

    return resultadoAsistencia
        .startsWith('rechazada');
  }

  bool get activa {

    return estado == 'activa';
  }

  bool get completada {

    return estado == 'completada';
  }

  bool get pendiente {

    return estado == 'pendiente';
  }

  Duration get tiempoValido {

    return Duration(
      seconds: tiempoValidoSegundos,
    );
  }

  Duration get tiempoFuera {

    return Duration(
      seconds:
          tiempoFueraPerimetroSegundos,
    );
  }

  // ─────────────────────────────────────────────
  // TO JSON
  // ─────────────────────────────────────────────

  Map<String, dynamic> toJson() {

    return {

      'id': id,

      'clase_id': claseId,

      'perimetro_id': perimetroId,

      'user_id': userId,

      'estado': estado,

      'resultado_asistencia':
          resultadoAsistencia,

      'heartbeats_recibidos':
          heartbeatsRecibidos,

      'heartbeats_validos_dentro_perimetro':
          heartbeatsValidos,

      'heartbeats_invalidos_fuera_perimetro':
          heartbeatsInvalidos,

      'total_heartbeats_esperados':
          totalHeartbeatsEsperados,

      'tiempo_valido_segundos':
          tiempoValidoSegundos,

      'tiempo_fuera_perimetro_segundos':
          tiempoFueraPerimetroSegundos,

      'hora_inicio_programada':
          horaInicioProgramada,

      'hora_fin_programada':
          horaFinProgramada,

      'hora_entrada_real':
          horaEntradaReal,

      'hora_salida_real':
          horaSalidaReal,

      'latitud_entrada':
          latitudEntrada,

      'longitud_entrada':
          longitudEntrada,

      'precision_entrada':
          precisionEntrada,

      'latitud_salida':
          latitudSalida,

      'longitud_salida':
          longitudSalida,

      'precision_salida':
          precisionSalida,

      'intervalo_heartbeat_esperado':
          intervaloHeartbeatEsperado,

      'umbral_aprobacion_porcentaje':
          umbralAprobacion,

      'observaciones':
          observaciones,

      'metadata':
          metadata,
    };
  }
}