// lib/features/asistencia/models/sesion_model.dart
class SesionModel {
  final int id;
  final int? claseId;
  final String estado;
  final String resultadoAsistencia;
  final int heartbeatsRecibidos;
  final int heartbeatsValidos;
  final int totalHeartbeatsEsperados;
  final String? horaEntradaReal;
  final String? horaSalidaReal;
  final String? observaciones;

  SesionModel({
    required this.id,
    this.claseId,
    required this.estado,
    required this.resultadoAsistencia,
    required this.heartbeatsRecibidos,
    required this.heartbeatsValidos,
    required this.totalHeartbeatsEsperados,
    this.horaEntradaReal,
    this.horaSalidaReal,
    this.observaciones,
  });

  factory SesionModel.fromJson(Map<String, dynamic> json) => SesionModel(
    id: json['id'],
    claseId: json['clase_id'],
    estado: json['estado'] ?? 'pendiente',
    resultadoAsistencia: json['resultado_asistencia'] ?? 'pendiente',
    heartbeatsRecibidos: json['heartbeats_recibidos'] ?? 0,
    heartbeatsValidos: json['heartbeats_validos_dentro_perimetro'] ?? 0,
    totalHeartbeatsEsperados: json['total_heartbeats_esperados'] ?? 0,
    horaEntradaReal: json['hora_entrada_real'],
    horaSalidaReal: json['hora_salida_real'],
    observaciones: json['observaciones'],
  );

  /// Porcentaje de cumplimiento calculado en el cliente
  double get porcentajeCumplimiento {
    if (totalHeartbeatsEsperados <= 0) return 0.0;
    return (heartbeatsValidos / totalHeartbeatsEsperados) * 100;
  }

  bool get aprobada => resultadoAsistencia == 'aprobada';
  bool get activa   => estado == 'activa';
  bool get completada => estado == 'completada';
}