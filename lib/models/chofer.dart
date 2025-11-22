class Chofer {
  String? id;
  String nombre;
  DateTime fechaInicio;
  String numeroTaxi;
  String domicilio;
  String telefono;
  double adeudo;
  List<Abono> abonos;
  bool alCorriente;
  String? fotoUrl;
  DateTime? fechaCorte;

  Chofer({
    this.id,
    required this.nombre,
    required this.fechaInicio,
    required this.numeroTaxi,
    required this.domicilio,
    required this.telefono,
    required this.adeudo,
    required this.abonos,
    required this.alCorriente,
    this.fotoUrl,
    this.fechaCorte,
  });

  double get totalAbonado {
    return abonos.fold(0.0, (sum, abono) => sum + abono.monto);
  }

  double get saldoPendiente {
    return adeudo - totalAbonado;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'fechaInicio': fechaInicio.toIso8601String(),
      'numeroTaxi': numeroTaxi,
      'domicilio': domicilio,
      'telefono': telefono,
      'adeudo': adeudo,
      'abonos': abonos.map((a) => a.toMap()).toList(),
      'alCorriente': alCorriente,
      'fotoUrl': fotoUrl,
      'fechaCorte': fechaCorte?.toIso8601String(),
    };
  }

  factory Chofer.fromMap(Map<String, dynamic> map) {
    return Chofer(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      fechaInicio: DateTime.parse(map['fechaInicio']),
      numeroTaxi: map['numeroTaxi'] ?? '',
      domicilio: map['domicilio'] ?? '',
      telefono: map['telefono'] ?? '',
      adeudo: (map['adeudo'] ?? 0.0).toDouble(),
      abonos: (map['abonos'] as List?)
              ?.map((a) => Abono.fromMap(a as Map<String, dynamic>))
              .toList() ??
          [],
      alCorriente: map['alCorriente'] ?? false,
      fotoUrl: map['fotoUrl'],
      fechaCorte: map['fechaCorte'] != null ? DateTime.parse(map['fechaCorte']) : null,
    );
  }
}

class Abono {
  DateTime fecha;
  double monto;

  Abono({
    required this.fecha,
    required this.monto,
  });

  Map<String, dynamic> toMap() {
    return {
      'fecha': fecha.toIso8601String(),
      'monto': monto,
    };
  }

  factory Abono.fromMap(Map<String, dynamic> map) {
    return Abono(
      fecha: DateTime.parse(map['fecha']),
      monto: (map['monto'] ?? 0.0).toDouble(),
    );
  }
}
