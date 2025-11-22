class Cliente {
  String? id;
  String nombre;
  String? numeroTaxi;
  String telefono;
  bool creditoActivo;
  double montoCredito;
  List<AbonoCliente> abonos;
  DateTime? fechaCorte;

  Cliente({
    this.id,
    required this.nombre,
    this.numeroTaxi,
    required this.telefono,
    required this.creditoActivo,
    required this.montoCredito,
    required this.abonos,
    this.fechaCorte,
  });

  double get totalAbonado {
    return abonos.fold(0.0, (sum, abono) => sum + abono.monto);
  }

  double get saldoPendiente {
    return montoCredito - totalAbonado;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'numeroTaxi': numeroTaxi,
      'telefono': telefono,
      'creditoActivo': creditoActivo,
      'montoCredito': montoCredito,
      'abonos': abonos.map((a) => a.toMap()).toList(),
    };
  }

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      numeroTaxi: map['numeroTaxi'],
      telefono: map['telefono'] ?? '',
      creditoActivo: map['creditoActivo'] ?? false,
      montoCredito: (map['montoCredito'] ?? 0.0).toDouble(),
      abonos: (map['abonos'] as List?)
              ?.map((a) => AbonoCliente.fromMap(a as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class AbonoCliente {
  DateTime fechaAbono;
  double monto;

  AbonoCliente({
    required this.fechaAbono,
    required this.monto,
  });

  Map<String, dynamic> toMap() {
    return {
      'fechaAbono': fechaAbono.toIso8601String(),
      'monto': monto,
    };
  }

  factory AbonoCliente.fromMap(Map<String, dynamic> map) {
    return AbonoCliente(
      fechaAbono: DateTime.parse(map['fechaAbono']),
      monto: (map['monto'] ?? 0.0).toDouble(),
    );
  }
}
