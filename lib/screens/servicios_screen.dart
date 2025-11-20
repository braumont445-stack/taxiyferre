import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/servicio.dart';
import '../models/taxi.dart';
import '../models/chofer.dart';
import '../services/database_service.dart';

class ServiciosScreen extends StatefulWidget {
  const ServiciosScreen({super.key});

  @override
  State<ServiciosScreen> createState() => _ServiciosScreenState();
}

class _ServiciosScreenState extends State<ServiciosScreen> {
  List<Servicio> servicios = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadServicios();
  }

  Future<void> _loadServicios() async {
    setState(() => isLoading = true);
    try {
      final data = await DatabaseService.getAll(DatabaseService.serviciosBox);
      setState(() {
        servicios = data.map((e) => Servicio.fromMap(e)).toList();
        servicios.sort((a, b) => b.fechaServicio.compareTo(a.fechaServicio));
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error cargando servicios: $e');
      }
      setState(() => isLoading = false);
    }
  }

  Future<void> _showServicioForm() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ServicioFormScreen(),
      ),
    );
    _loadServicios();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Servicios'),
        backgroundColor: Colors.red,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : servicios.isEmpty
              ? const Center(child: Text('No hay servicios registrados'))
              : ListView.builder(
                  itemCount: servicios.length,
                  itemBuilder: (context, index) {
                    final servicio = servicios[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: servicio.tipoCliente == 'taxi'
                              ? Colors.orange
                              : Colors.blue,
                          child: Icon(
                            servicio.tipoCliente == 'taxi'
                                ? Icons.local_taxi
                                : Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          servicio.tipoServicio,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              DateFormat('dd/MM/yyyy')
                                  .format(servicio.fechaServicio),
                            ),
                            if (servicio.numeroTaxi != null)
                              Text('Taxi: ${servicio.numeroTaxi}'),
                            if (servicio.nombreChofer != null)
                              Text('Chofer: ${servicio.nombreChofer}'),
                            Text(
                              'Total: \$${servicio.costoTotal.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                            if (servicio.deudaAgregada)
                              const Text(
                                '⚠️ Deuda agregada',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showServicioForm,
        backgroundColor: Colors.red,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ServicioFormScreen extends StatefulWidget {
  const ServicioFormScreen({super.key});

  @override
  State<ServicioFormScreen> createState() => _ServicioFormScreenState();
}

class _ServicioFormScreenState extends State<ServicioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String tipoServicioSeleccionado = 'Cambio de Aceite';
  String tipoCliente = 'taxi';
  String? numeroTaxiSeleccionado;
  
  final Map<String, double> preciosServicios = {
    'Cambio de Aceite': 450.0,
    'Cambio de Bujías': 720.0,
    'Cambio de Filtros': 320.0,
    'Servicios Varios': 0.0,
  };
  
  late TextEditingController _precioController;
  DateTime fechaServicio = DateTime.now();
  
  List<Taxi> taxis = [];
  Taxi? taxiSeleccionado;
  Chofer? choferDelTaxi;

  @override
  void initState() {
    super.initState();
    _precioController = TextEditingController(
      text: preciosServicios[tipoServicioSeleccionado]!.toString(),
    );
    _loadTaxis();
  }

  Future<void> _loadTaxis() async {
    final data = await DatabaseService.getAll(DatabaseService.taxisBox);
    setState(() {
      taxis = data.map((e) => Taxi.fromMap(e)).toList();
    });
  }

  Future<void> _loadChoferDelTaxi(String numeroTaxi) async {
    final taxi = taxis.firstWhere((t) => t.numeroTaxi == numeroTaxi);
    
    if (taxi.idChofer != null) {
      final choferData = await DatabaseService.get(
        DatabaseService.choferesBox,
        taxi.idChofer!,
      );
      
      if (choferData != null) {
        setState(() {
          taxiSeleccionado = taxi;
          choferDelTaxi = Chofer.fromMap(choferData);
        });
      }
    } else {
      setState(() {
        taxiSeleccionado = taxi;
        choferDelTaxi = null;
      });
    }
  }

  @override
  void dispose() {
    _precioController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fechaServicio,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != fechaServicio) {
      setState(() {
        fechaServicio = picked;
      });
    }
  }

  Future<void> _saveServicio() async {
    if (_formKey.currentState!.validate()) {
      final costoTotal = double.tryParse(_precioController.text) ?? 0.0;
      
      // Si es taxi y hay chofer, agregar deuda
      bool deudaAgregada = false;
      if (tipoCliente == 'taxi' && choferDelTaxi != null) {
        choferDelTaxi!.adeudo += costoTotal;
        choferDelTaxi!.alCorriente = choferDelTaxi!.saldoPendiente <= 0;
        
        await DatabaseService.save(
          DatabaseService.choferesBox,
          choferDelTaxi!.id!,
          choferDelTaxi!.toMap(),
        );
        
        deudaAgregada = true;
      }

      // Actualizar último servicio del taxi
      if (tipoCliente == 'taxi' && taxiSeleccionado != null) {
        taxiSeleccionado!.ultimoServicio = fechaServicio;
        await DatabaseService.save(
          DatabaseService.taxisBox,
          taxiSeleccionado!.id!,
          taxiSeleccionado!.toMap(),
        );
      }

      final servicio = Servicio(
        id: DatabaseService.generateId(),
        tipoServicio: tipoServicioSeleccionado,
        precioBase: preciosServicios[tipoServicioSeleccionado]!,
        numeroTaxi: tipoCliente == 'taxi' ? numeroTaxiSeleccionado : null,
        tipoCliente: tipoCliente,
        nombreChofer: choferDelTaxi?.nombre,
        fechaServicio: fechaServicio,
        costoTotal: costoTotal,
        deudaAgregada: deudaAgregada,
      );

      await DatabaseService.save(
        DatabaseService.serviciosBox,
        servicio.id!,
        servicio.toMap(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              deudaAgregada
                  ? 'Servicio registrado. Deuda agregada a ${choferDelTaxi!.nombre}'
                  : 'Servicio registrado correctamente',
            ),
            backgroundColor: deudaAgregada ? Colors.orange : Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Servicio'),
        backgroundColor: Colors.red,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tipo de Servicio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: tipoServicioSeleccionado,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.build),
                          ),
                          items: preciosServicios.keys.map((servicio) {
                            return DropdownMenuItem(
                              value: servicio,
                              child: Text(servicio),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() {
                              tipoServicioSeleccionado = value!;
                              _precioController.text =
                                  preciosServicios[value]!.toString();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Precio del Servicio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextFormField(
                          controller: _precioController,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.attach_money),
                            labelText: 'Costo Total',
                          ),
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor ingrese el precio';
                            }
                            return null;
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Fecha del Servicio',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ListTile(
                          title: Text(
                            DateFormat('dd/MM/yyyy').format(fechaServicio),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: () => _selectDate(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(color: Colors.grey.shade400),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Tipo de Cliente',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        DropdownButtonFormField<String>(
                          value: tipoCliente,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.category),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'taxi',
                              child: Text('Taxi'),
                            ),
                            DropdownMenuItem(
                              value: 'particular',
                              child: Text('Particular'),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              tipoCliente = value!;
                              numeroTaxiSeleccionado = null;
                              taxiSeleccionado = null;
                              choferDelTaxi = null;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (tipoCliente == 'taxi') ...[
                  const SizedBox(height: 16),
                  Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Buscar Taxi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            value: numeroTaxiSeleccionado,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.local_taxi),
                              labelText: 'Seleccionar Taxi',
                            ),
                            items: taxis.map((taxi) {
                              return DropdownMenuItem(
                                value: taxi.numeroTaxi,
                                child: Text(
                                  '${taxi.numeroTaxi} - ${taxi.modelo}',
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                numeroTaxiSeleccionado = value;
                                if (value != null) {
                                  _loadChoferDelTaxi(value);
                                }
                              });
                            },
                            validator: (value) {
                              if (tipoCliente == 'taxi' &&
                                  (value == null || value.isEmpty)) {
                                return 'Por favor seleccione un taxi';
                              }
                              return null;
                            },
                          ),
                          if (choferDelTaxi != null) ...[
                            const SizedBox(height: 16),
                            const Divider(),
                            const SizedBox(height: 8),
                            const Text(
                              'Información del Chofer',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Nombre: ${choferDelTaxi!.nombre}'),
                            Text('Tel: ${choferDelTaxi!.telefono}'),
                            Text(
                              'Adeudo Actual: \$${choferDelTaxi!.saldoPendiente.toStringAsFixed(2)}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: Colors.orange,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'El costo del servicio se sumará al adeudo del chofer. Nuevo adeudo: \$${(choferDelTaxi!.saldoPendiente + (double.tryParse(_precioController.text) ?? 0.0)).toStringAsFixed(2)}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (numeroTaxiSeleccionado != null) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.warning, color: Colors.orange),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Este taxi no tiene chofer asignado. No se agregará deuda.',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _saveServicio,
                  icon: const Icon(Icons.save),
                  label: const Text('Registrar Servicio'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
