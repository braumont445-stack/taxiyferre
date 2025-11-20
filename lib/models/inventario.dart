class Inventario {
  String? id;
  String nombre;
  double precio;
  int cantidad;

  Inventario({
    this.id,
    required this.nombre,
    required this.precio,
    required this.cantidad,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'cantidad': cantidad,
    };
  }

  factory Inventario.fromMap(Map<String, dynamic> map) {
    return Inventario(
      id: map['id'],
      nombre: map['nombre'] ?? '',
      precio: (map['precio'] ?? 0.0).toDouble(),
      cantidad: map['cantidad'] ?? 0,
    );
  }
}
