class Proveedor {
  String? id;
  String nombre;
  String telefono;
  double adeudoTotal;
  DateTime? fechaUltimoAdeudo;
  List<AbonoProveedor> abonos;

  Proveedor({
    this.id,
    required this.nombre,
    required this.telefono,
    required this.adeudoTotal,
    this.fechaUltimoAdeudo,
    required this.abonos,
  });

  double get totalAbonado {
    return abonos.fold(0.0, (sum, abono) => sum + abono.monto);
  }

  double get saldoPendiente {
    return adeudoTotal - totalAbonado;
  }

  bool get tieneAdeudo {
    return saldoPendiente > 0;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'adeudoTotal': adeudoTotal,
      'fechaUltimoAdeudo': fechaUltimoAdeudo?.toIso8601String(),
      'abonos': abonos.map((a) => a.toMap()).toList(),
    };
  }

  factory Proveedor.fromMap(Map<String, dynamic> map) {
    return Proveedor(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      telefono: map['telefono'] ?? '',
      adeudoTotal: (map['adeudoTotal'] ?? 0.0).toDouble(),
      fechaUltimoAdeudo: map['fechaUltimoAdeudo'] != null
          ? DateTime.parse(map['fechaUltimoAdeudo'])
          : null,
      abonos: (map['abonos'] as List?)
              ?.map((a) => AbonoProveedor.fromMap(a as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class AbonoProveedor {
  DateTime fecha;
  double monto;

  AbonoProveedor({
    required this.fecha,
    required this.monto,
  });

  Map<String, dynamic> toMap() {
    return {
      'fecha': fecha.toIso8601String(),
      'monto': monto,
    };
  }

  factory AbonoProveedor.fromMap(Map<String, dynamic> map) {
    return AbonoProveedor(
      fecha: DateTime.parse(map['fecha']),
      monto: (map['monto'] ?? 0.0).toDouble(),
    );
  }
}
