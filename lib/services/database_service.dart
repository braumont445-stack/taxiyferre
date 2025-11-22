import 'package:hive_flutter/hive_flutter.dart';
import '../models/chofer.dart';
import '../models/taxi.dart';
import '../models/cliente.dart';
import '../models/proveedor.dart';
import '../models/inventario.dart';
import '../models/servicio.dart';

class DatabaseService {
  static const String choferesBox = 'choferes';
  static const String taxisBox = 'taxis';
  static const String clientesBox = 'clientes';
  static const String proveedoresBox = 'proveedores';
  static const String inventarioBox = 'inventario';
  static const String serviciosBox = 'servicios';

  // Inicializar Hive y crear datos de ejemplo
  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Abrir todas las cajas
    await Hive.openBox(choferesBox);
    await Hive.openBox(taxisBox);
    await Hive.openBox(clientesBox);
    await Hive.openBox(proveedoresBox);
    await Hive.openBox(inventarioBox);
    await Hive.openBox(serviciosBox);

    // Inicializar datos de ejemplo si las cajas están vacías
    await _initializeSampleData();
  }

  static Future<void> _initializeSampleData() async {
    final choferesBoxInstance = Hive.box(choferesBox);
    
    if (choferesBoxInstance.isEmpty) {
      // Datos de ejemplo para Choferes
      final sampleChoferes = [
        Chofer(
          id: 'chofer_karim',
          nombre: 'KARIM ALEJANDRO LARA CABRERA',
          fechaInicio: DateTime.now(),
          numeroTaxi: 'Ntp 1763',
          domicilio: 'PLUTONIO #49, FRACC JAZMINES',
          telefono: '311 159 70 74',
          adeudo: 0.0,
          abonos: [],
          alCorriente: true,
        ),
        Chofer(
          id: '1',
          nombre: 'Juan Pérez García',
          fechaInicio: DateTime(2023, 1, 15),
          numeroTaxi: 'T-001',
          domicilio: 'Av. Juárez #123, Col. Centro',
          telefono: '5551234567',
          adeudo: 5000.0,
          abonos: [
            Abono(fecha: DateTime(2024, 10, 1), monto: 2000.0),
            Abono(fecha: DateTime(2024, 10, 15), monto: 1500.0),
          ],
          alCorriente: false,
        ),
        Chofer(
          id: '2',
          nombre: 'María González López',
          fechaInicio: DateTime(2023, 3, 10),
          numeroTaxi: 'T-002',
          domicilio: 'Calle Morelos #456, Col. Reforma',
          telefono: '5552345678',
          adeudo: 8000.0,
          abonos: [
            Abono(fecha: DateTime(2024, 9, 20), monto: 8000.0),
          ],
          alCorriente: true,
        ),
        Chofer(
          id: '3',
          nombre: 'Carlos Ramírez Sánchez',
          fechaInicio: DateTime(2023, 5, 20),
          numeroTaxi: 'T-003',
          domicilio: 'Blvd. Miguel Hidalgo #789',
          telefono: '5553456789',
          adeudo: 12000.0,
          abonos: [
            Abono(fecha: DateTime(2024, 10, 5), monto: 3000.0),
          ],
          alCorriente: false,
        ),
      ];

      for (var chofer in sampleChoferes) {
        await choferesBoxInstance.put(chofer.id, chofer.toMap());
      }

      // Datos de ejemplo para Taxis
      final taxisBoxInstance = Hive.box(taxisBox);
      final sampleTaxis = [
        Taxi(
          id: '1',
          numeroTaxi: 'T-001',
          estado: 'trabajando',
          modelo: 'Nissan Versa 2020',
          placas: 'ABC-123-D',
          idChofer: '1',
          nombreChofer: 'Juan Pérez García',
          ultimoServicio: DateTime(2024, 9, 1),
          kmUltimoServicio: 45000,
          numeroPermiso: 'PERM-001',
          tipoPermiso: 'propio',
        ),
        Taxi(
          id: '2',
          numeroTaxi: 'T-002',
          estado: 'trabajando',
          modelo: 'Toyota Yaris 2021',
          placas: 'XYZ-456-E',
          idChofer: '2',
          nombreChofer: 'María González López',
          ultimoServicio: DateTime(2024, 4, 15),
          kmUltimoServicio: 52000,
          numeroPermiso: 'PERM-002',
          tipoPermiso: 'rentado',
        ),
        Taxi(
          id: '3',
          numeroTaxi: 'T-003',
          estado: 'parado',
          modelo: 'Chevrolet Aveo 2019',
          placas: 'DEF-789-F',
          ultimoServicio: DateTime(2024, 10, 10),
          kmUltimoServicio: 38000,
          numeroPermiso: 'PERM-003',
          tipoPermiso: 'propio',
        ),
      ];

      for (var taxi in sampleTaxis) {
        await taxisBoxInstance.put(taxi.id, taxi.toMap());
      }

      // Datos de ejemplo para Clientes
      final clientesBoxInstance = Hive.box(clientesBox);
      final sampleClientes = [
        Cliente(
          id: '1',
          nombre: 'Roberto Martínez',
          numeroTaxi: 'T-001',
          telefono: '5554567890',
          creditoActivo: true,
          montoCredito: 8000.0,
          abonos: [
            AbonoCliente(fechaAbono: DateTime(2024, 10, 1), monto: 3000.0),
          ],
        ),
        Cliente(
          id: '2',
          nombre: 'Laura Hernández',
          numeroTaxi: 'T-002',
          telefono: '5555678901',
          creditoActivo: false,
          montoCredito: 0.0,
          abonos: [],
        ),
      ];

      for (var cliente in sampleClientes) {
        await clientesBoxInstance.put(cliente.id, cliente.toMap());
      }

      // Datos de ejemplo para Proveedores
      final proveedoresBoxInstance = Hive.box(proveedoresBox);
      final sampleProveedores = [
        Proveedor(
          id: '1',
          nombre: 'Refacciones AutoPartes SA',
          telefono: '5557890123',
          adeudoTotal: 25000.0,
          fechaUltimoAdeudo: DateTime(2024, 10, 1),
          abonos: [
            AbonoProveedor(fecha: DateTime(2024, 10, 10), monto: 10000.0),
          ],
        ),
        Proveedor(
          id: '2',
          nombre: 'Lubricantes México',
          telefono: '5558901234',
          adeudoTotal: 8000.0,
          fechaUltimoAdeudo: DateTime(2024, 9, 25),
          abonos: [
            AbonoProveedor(fecha: DateTime(2024, 9, 25), monto: 8000.0),
          ],
        ),
      ];

      for (var proveedor in sampleProveedores) {
        await proveedoresBoxInstance.put(proveedor.id, proveedor.toMap());
      }

      // Datos de ejemplo para Inventario
      final inventarioBoxInstance = Hive.box(inventarioBox);
      final sampleInventario = [
        Inventario(id: '1', nombre: 'Aceite Motor 10W-40', precio: 250.0, cantidad: 50),
        Inventario(id: '2', nombre: 'Filtro de Aceite', precio: 120.0, cantidad: 30),
        Inventario(id: '3', nombre: 'Bujías NGK', precio: 180.0, cantidad: 40),
        Inventario(id: '4', nombre: 'Filtro de Aire', precio: 150.0, cantidad: 25),
        Inventario(id: '5', nombre: 'Pastillas de Freno', precio: 450.0, cantidad: 20),
      ];

      for (var item in sampleInventario) {
        await inventarioBoxInstance.put(item.id, item.toMap());
      }

      // Datos de ejemplo para Servicios
      final serviciosBoxInstance = Hive.box(serviciosBox);
      final sampleServicios = [
        Servicio(
          id: '1',
          tipoServicio: 'Cambio de Aceite',
          precioBase: 450.0,
          numeroTaxi: 'T-001',
          tipoCliente: 'taxi',
          nombreChofer: 'Juan Pérez García',
          fechaServicio: DateTime(2024, 9, 1),
          costoTotal: 450.0,
          deudaAgregada: true,
        ),
        Servicio(
          id: '2',
          tipoServicio: 'Cambio de Bujías',
          precioBase: 720.0,
          tipoCliente: 'particular',
          fechaServicio: DateTime(2024, 10, 5),
          costoTotal: 720.0,
          deudaAgregada: false,
        ),
      ];

      for (var servicio in sampleServicios) {
        await serviciosBoxInstance.put(servicio.id, servicio.toMap());
      }
    }
  }

  // Métodos CRUD genéricos
  static Future<void> save(String boxName, String id, Map<String, dynamic> data) async {
    final box = Hive.box(boxName);
    await box.put(id, data);
  }

  static Future<Map<String, dynamic>?> get(String boxName, String id) async {
    final box = Hive.box(boxName);
    final data = box.get(id);
    return data != null ? Map<String, dynamic>.from(data) : null;
  }

  static Future<List<Map<String, dynamic>>> getAll(String boxName) async {
    final box = Hive.box(boxName);
    return box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Future<void> delete(String boxName, String id) async {
    final box = Hive.box(boxName);
    await box.delete(id);
  }

  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
}
