#!/usr/bin/env python3
"""
Script para inicializar Firebase Firestore con datos de ejemplo
para la aplicación de Renta de Taxis y Refaccionaria
"""

try:
    import firebase_admin
    from firebase_admin import credentials, firestore
    print("✅ firebase-admin importado correctamente")
except ImportError as e:
    print(f"❌ Error al importar firebase-admin: {e}")
    print("📦 INSTALACIÓN REQUERIDA:")
    print("pip install firebase-admin==7.1.0")
    exit(1)

from datetime import datetime, timedelta
import random

# Inicializar Firebase Admin SDK
cred = credentials.Certificate("/opt/flutter/firebase-admin-sdk.json")
firebase_admin.initialize_app(cred)

db = firestore.client()

print("🔥 Inicializando base de datos Firebase Firestore...")

# Función para verificar si la base de datos Firestore existe
def check_firestore_database():
    try:
        # Intentar crear una colección temporal
        test_ref = db.collection('_test_collection').document('_test_doc')
        test_ref.set({'test': True})
        test_ref.delete()
        print("✅ Base de datos Firestore detectada y funcionando")
        return True
    except Exception as e:
        error_msg = str(e)
        if 'NOT_FOUND' in error_msg or 'FAILED_PRECONDITION' in error_msg:
            print("❌ Base de datos Firestore NO encontrada")
            print("\n📋 PASOS PARA CREAR LA BASE DE DATOS:")
            print("1. Ve a Firebase Console: https://console.firebase.google.com/")
            print("2. Selecciona tu proyecto")
            print("3. Navega a: Build → Firestore Database")
            print("4. Haz clic en 'Create Database'")
            print("5. Elige el modo de producción o prueba")
            print("6. Selecciona la ubicación de la base de datos")
            print("\n⚠️  Sin este paso, las operaciones de Firebase fallarán.")
            return False
        else:
            print(f"⚠️  Error inesperado al verificar la base de datos: {e}")
            return False

# Verificar que existe la base de datos
if not check_firestore_database():
    print("\n❌ No se puede continuar sin una base de datos Firestore activa.")
    exit(1)

print("\n📊 Creando colecciones y datos de ejemplo...\n")

# === COLECCIÓN: CHOFERES ===
print("👨‍✈️ Creando colección 'choferes'...")
choferes_data = [
    {
        'nombre': 'Juan Pérez García',
        'fecha_inicio': datetime(2023, 1, 15),
        'numero_taxi': 'T-001',
        'domicilio': 'Av. Juárez #123, Col. Centro',
        'telefono': '5551234567',
        'adeudo': 5000.0,
        'abonos': [
            {'fecha': datetime(2024, 10, 1), 'monto': 2000.0},
            {'fecha': datetime(2024, 10, 15), 'monto': 1500.0}
        ],
        'total_abonado': 3500.0,
        'al_corriente': False
    },
    {
        'nombre': 'María González López',
        'fecha_inicio': datetime(2023, 3, 10),
        'numero_taxi': 'T-002',
        'domicilio': 'Calle Morelos #456, Col. Reforma',
        'telefono': '5552345678',
        'adeudo': 0.0,
        'abonos': [
            {'fecha': datetime(2024, 9, 20), 'monto': 8000.0}
        ],
        'total_abonado': 8000.0,
        'al_corriente': True
    },
    {
        'nombre': 'Carlos Ramírez Sánchez',
        'fecha_inicio': datetime(2023, 5, 20),
        'numero_taxi': 'T-003',
        'domicilio': 'Blvd. Miguel Hidalgo #789, Col. Independencia',
        'telefono': '5553456789',
        'adeudo': 12000.0,
        'abonos': [
            {'fecha': datetime(2024, 10, 5), 'monto': 3000.0}
        ],
        'total_abonado': 3000.0,
        'al_corriente': False
    }
]

for chofer in choferes_data:
    db.collection('choferes').add(chofer)
    print(f"  ✓ Chofer agregado: {chofer['nombre']}")

# === COLECCIÓN: TAXIS ===
print("\n🚕 Creando colección 'taxis'...")
taxis_data = [
    {
        'numero_taxi': 'T-001',
        'estado': 'trabajando',
        'modelo': 'Nissan Versa 2020',
        'placas': 'ABC-123-D',
        'id_chofer': 'Juan Pérez García',
        'ultimo_servicio': datetime(2024, 9, 1),
        'km_ultimo_servicio': 45000,
        'requiere_servicio': False
    },
    {
        'numero_taxi': 'T-002',
        'estado': 'trabajando',
        'modelo': 'Toyota Yaris 2021',
        'placas': 'XYZ-456-E',
        'id_chofer': 'María González López',
        'ultimo_servicio': datetime(2024, 4, 15),
        'km_ultimo_servicio': 52000,
        'requiere_servicio': True
    },
    {
        'numero_taxi': 'T-003',
        'estado': 'parado',
        'modelo': 'Chevrolet Aveo 2019',
        'placas': 'DEF-789-F',
        'id_chofer': None,
        'ultimo_servicio': datetime(2024, 10, 10),
        'km_ultimo_servicio': 38000,
        'requiere_servicio': False
    }
]

for taxi in taxis_data:
    db.collection('taxis').add(taxi)
    print(f"  ✓ Taxi agregado: {taxi['numero_taxi']} - {taxi['modelo']}")

# === COLECCIÓN: CLIENTES ===
print("\n👥 Creando colección 'clientes'...")
clientes_data = [
    {
        'nombre': 'Roberto Martínez',
        'numero_taxi': 'T-001',
        'telefono': '5554567890',
        'credito_activo': True,
        'monto_credito': 8000.0,
        'abonos': [
            {'fecha_abono': datetime(2024, 10, 1), 'monto': 3000.0}
        ],
        'saldo_pendiente': 5000.0
    },
    {
        'nombre': 'Laura Hernández',
        'numero_taxi': 'T-002',
        'telefono': '5555678901',
        'credito_activo': False,
        'monto_credito': 0.0,
        'abonos': [],
        'saldo_pendiente': 0.0
    },
    {
        'nombre': 'Pedro Jiménez',
        'numero_taxi': None,
        'telefono': '5556789012',
        'credito_activo': True,
        'monto_credito': 15000.0,
        'abonos': [
            {'fecha_abono': datetime(2024, 9, 15), 'monto': 5000.0},
            {'fecha_abono': datetime(2024, 10, 15), 'monto': 5000.0}
        ],
        'saldo_pendiente': 5000.0
    }
]

for cliente in clientes_data:
    db.collection('clientes').add(cliente)
    print(f"  ✓ Cliente agregado: {cliente['nombre']}")

# === COLECCIÓN: PROVEEDORES ===
print("\n🏢 Creando colección 'proveedores'...")
proveedores_data = [
    {
        'nombre': 'Refacciones AutoPartes SA',
        'telefono': '5557890123',
        'adeudo_total': 25000.0,
        'fecha_ultimo_adeudo': datetime(2024, 10, 1),
        'abonos': [
            {'fecha': datetime(2024, 10, 10), 'monto': 10000.0}
        ],
        'saldo_pendiente': 15000.0
    },
    {
        'nombre': 'Lubricantes México',
        'telefono': '5558901234',
        'adeudo_total': 0.0,
        'fecha_ultimo_adeudo': None,
        'abonos': [
            {'fecha': datetime(2024, 9, 25), 'monto': 8000.0}
        ],
        'saldo_pendiente': 0.0
    },
    {
        'nombre': 'Llantas y Servicios del Norte',
        'telefono': '5559012345',
        'adeudo_total': 18000.0,
        'fecha_ultimo_adeudo': datetime(2024, 10, 15),
        'abonos': [
            {'fecha': datetime(2024, 10, 20), 'monto': 6000.0}
        ],
        'saldo_pendiente': 12000.0
    }
]

for proveedor in proveedores_data:
    db.collection('proveedores').add(proveedor)
    print(f"  ✓ Proveedor agregado: {proveedor['nombre']}")

# === COLECCIÓN: INVENTARIO ===
print("\n📦 Creando colección 'inventario'...")
inventario_data = [
    {
        'nombre': 'Aceite Motor 10W-40',
        'precio': 250.0,
        'cantidad': 50
    },
    {
        'nombre': 'Filtro de Aceite',
        'precio': 120.0,
        'cantidad': 30
    },
    {
        'nombre': 'Bujías NGK',
        'precio': 180.0,
        'cantidad': 40
    },
    {
        'nombre': 'Filtro de Aire',
        'precio': 150.0,
        'cantidad': 25
    },
    {
        'nombre': 'Pastillas de Freno',
        'precio': 450.0,
        'cantidad': 20
    },
    {
        'nombre': 'Balatas Traseras',
        'precio': 380.0,
        'cantidad': 18
    },
    {
        'nombre': 'Anticongelante',
        'precio': 200.0,
        'cantidad': 35
    },
    {
        'nombre': 'Limpia Parabrisas',
        'precio': 90.0,
        'cantidad': 45
    }
]

for item in inventario_data:
    db.collection('inventario').add(item)
    print(f"  ✓ Producto agregado: {item['nombre']}")

# === COLECCIÓN: SERVICIOS ===
print("\n🔧 Creando colección 'servicios'...")
servicios_data = [
    {
        'tipo_servicio': 'Cambio de Aceite',
        'precio_base': 450.0,
        'numero_taxi': 'T-001',
        'tipo_cliente': 'taxi',
        'nombre_chofer': 'Juan Pérez García',
        'fecha_servicio': datetime(2024, 9, 1),
        'costo_total': 450.0,
        'deuda_agregada': True
    },
    {
        'tipo_servicio': 'Cambio de Bujías',
        'precio_base': 720.0,
        'numero_taxi': None,
        'tipo_cliente': 'particular',
        'nombre_chofer': None,
        'fecha_servicio': datetime(2024, 10, 5),
        'costo_total': 720.0,
        'deuda_agregada': False
    },
    {
        'tipo_servicio': 'Cambio de Filtros',
        'precio_base': 320.0,
        'numero_taxi': 'T-002',
        'tipo_cliente': 'taxi',
        'nombre_chofer': 'María González López',
        'fecha_servicio': datetime(2024, 10, 10),
        'costo_total': 320.0,
        'deuda_agregada': False
    },
    {
        'tipo_servicio': 'Servicios Varios',
        'precio_base': 850.0,
        'numero_taxi': 'T-003',
        'tipo_cliente': 'taxi',
        'nombre_chofer': 'Carlos Ramírez Sánchez',
        'fecha_servicio': datetime(2024, 10, 15),
        'costo_total': 850.0,
        'deuda_agregada': True
    }
]

for servicio in servicios_data:
    db.collection('servicios').add(servicio)
    print(f"  ✓ Servicio agregado: {servicio['tipo_servicio']}")

print("\n✅ Base de datos inicializada correctamente!")
print("\n📊 Resumen de colecciones creadas:")
print(f"  • Choferes: {len(choferes_data)} registros")
print(f"  • Taxis: {len(taxis_data)} registros")
print(f"  • Clientes: {len(clientes_data)} registros")
print(f"  • Proveedores: {len(proveedores_data)} registros")
print(f"  • Inventario: {len(inventario_data)} registros")
print(f"  • Servicios: {len(servicios_data)} registros")
print("\n🎉 ¡Listo para usar la aplicación Flutter!")
