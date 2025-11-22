import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'services/database_service.dart';
import 'services/firebase_service.dart';
import 'screens/dashboard_screen.dart';
import 'screens/choferes_screen.dart';
import 'screens/taxis_screen.dart';
import 'screens/clientes_screen.dart';
import 'screens/proveedores_screen.dart';
import 'screens/inventario_screen.dart';
import 'screens/servicios_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Intentar inicializar Firebase primero
  bool useFirebase = false;
  try {
    await Firebase.initializeApp();
    await FirebaseService.init();
    useFirebase = true;
    if (kDebugMode) {
      debugPrint('✅ Firebase inicializado correctamente');
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint('⚠️  Firebase no disponible, usando Hive como fallback: $e');
    }
    // Si Firebase falla, usar Hive
    try {
      await DatabaseService.init();
      if (kDebugMode) {
        debugPrint('✅ Hive inicializado correctamente como fallback');
      }
    } catch (e2) {
      if (kDebugMode) {
        debugPrint('❌ Error al inicializar base de datos: $e2');
      }
    }
  }
  
  runApp(RefaApp(useFirebase: useFirebase));
}

class RefaApp extends StatelessWidget {
  final bool useFirebase;
  
  const RefaApp({super.key, this.useFirebase = false});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Refa - Renta de Taxis',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: true,
          elevation: 0,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Refa - Sistema de Gestión',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        actions: [
          IconButton(
            icon: const Icon(Icons.dashboard),
            tooltip: 'Dashboard - Resumen General',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            children: [
              _buildMenuCard(
                context,
                title: 'Choferes',
                icon: Icons.person,
                color: Colors.blue,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ChoferesScreen()),
                ),
              ),
              _buildMenuCard(
                context,
                title: 'Taxis',
                icon: Icons.local_taxi,
                color: Colors.orange,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const TaxisScreen()),
                ),
              ),
              _buildMenuCard(
                context,
                title: 'Clientes',
                icon: Icons.group,
                color: Colors.green,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ClientesScreen()),
                ),
              ),
              _buildMenuCard(
                context,
                title: 'Proveedores',
                icon: Icons.business,
                color: Colors.purple,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProveedoresScreen()),
                ),
              ),
              _buildMenuCard(
                context,
                title: 'Inventario',
                icon: Icons.inventory_2,
                color: Colors.teal,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const InventarioScreen()),
                ),
              ),
              _buildMenuCard(
                context,
                title: 'Servicios',
                icon: Icons.build,
                color: Colors.red,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ServiciosScreen()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withValues(alpha: 0.8),
                color.withValues(alpha: 0.6),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 64,
                color: Colors.white,
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
