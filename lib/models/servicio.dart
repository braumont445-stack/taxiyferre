class Servicio {
  String? id;
  String tipoServicio; // 'Cambio de Aceite', 'Cambio de Bujías', 'Cambio de Filtros', 'Servicios Varios'
  double precioBase;
  String? numeroTaxi;
  String tipoCliente; // 'taxi' o 'particular'
  String? nombreChofer;
  DateTime fechaServicio;
  double costoTotal;
  bool deudaAgregada;

  Servicio({
    this.id,
    required this.tipoServicio,
    required this.precioBase,
    this.numeroTaxi,
    required this.tipoCliente,
    this.nombreChofer,
    required this.fechaServicio,
    required this.costoTotal,
    required this.deudaAgregada,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tipoServicio': tipoServicio,
      'precioBase': precioBase,
      'numeroTaxi': numeroTaxi,
      'tipoCliente': tipoCliente,
      'nombreChofer': nombreChofer,
      'fechaServicio': fechaServicio.toIso8601String(),
      'costoTotal': costoTotal,
      'deudaAgregada': deudaAgregada,
    };
  }

  factory Servicio.fromMap(Map<String, dynamic> map) {
    return Servicio(
      id: map['id'],
      tipoServicio: map['tipoServicio'] ?? '',
      precioBase: (map['precioBase'] ?? 0.0).toDouble(),
      numeroTaxi: map['numeroTaxi'],
      tipoCliente: map['tipoCliente'] ?? 'particular',
      nombreChofer: map['nombreChofer'],
      fechaServicio: DateTime.parse(map['fechaServicio']),
      costoTotal: (map['costoTotal'] ?? 0.0).toDouble(),
      deudaAgregada: map['deudaAgregada'] ?? false,
    );
  }
}
