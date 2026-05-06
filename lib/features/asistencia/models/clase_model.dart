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
    final double? perimetroLat;
  final double? perimetroLng;
  final double? perimetroRadio;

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
  });

  factory ClaseModel.fromJson(Map<String, dynamic> json) => ClaseModel(
    id: json['id'],
    nombre: json['nombre'],
    fecha: json['fecha'],
    horaInicio: json['hora_inicio'],
    horaFin: json['hora_fin'],
    perimetroId: json['perimetro_id'],
    perimetroNombre: json['perimetro_nombre'] ?? '',
    toleranciaMinutos: json['tolerancia_minutos'] ?? 10,
    estadoAsistencia: json['estado_asistencia'] ?? 'pendiente',
     perimetroLat: (json['perimetro_lat'] as num?)?.toDouble(),
    perimetroLng: (json['perimetro_lng'] as num?)?.toDouble(),
    perimetroRadio: (json['perimetro_radio'] as num?)?.toDouble(),
  );
}