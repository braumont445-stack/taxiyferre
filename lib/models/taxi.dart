class Taxi {
  String? id;
  String numeroTaxi;
  String estado; // 'trabajando' o 'parado'
  String modelo;
  String placas;
  String? idChofer;
  String? nombreChofer;
  DateTime? ultimoServicio;
  int? kmUltimoServicio;

  Taxi({
    this.id,
    required this.numeroTaxi,
    required this.estado,
    required this.modelo,
    required this.placas,
    this.idChofer,
    this.nombreChofer,
    this.ultimoServicio,
    this.kmUltimoServicio,
  });

  bool get requiereServicio {
    if (ultimoServicio == null) return true;
    
    // Verificar si han pasado 6 meses
    final diferenciaMeses = DateTime.now().difference(ultimoServicio!).inDays ~/ 30;
    if (diferenciaMeses >= 6) return true;
    
    // Verificar si ha recorrido 10,000 km (aquí asumimos km actuales - se tendría que registrar)
    // Por ahora solo verificamos tiempo
    return false;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'numeroTaxi': numeroTaxi,
      'estado': estado,
      'modelo': modelo,
      'placas': placas,
      'idChofer': idChofer,
      'nombreChofer': nombreChofer,
      'ultimoServicio': ultimoServicio?.toIso8601String(),
      'kmUltimoServicio': kmUltimoServicio,
    };
  }

  factory Taxi.fromMap(Map<String, dynamic> map) {
    return Taxi(
      id: map['id'],
      numeroTaxi: map['numeroTaxi'] ?? '',
      estado: map['estado'] ?? 'parado',
      modelo: map['modelo'] ?? '',
      placas: map['placas'] ?? '',
      idChofer: map['idChofer'],
      nombreChofer: map['nombreChofer'],
      ultimoServicio: map['ultimoServicio'] != null
          ? DateTime.parse(map['ultimoServicio'])
          : null,
      kmUltimoServicio: map['kmUltimoServicio'],
    );
  }
}
