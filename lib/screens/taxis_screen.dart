import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/taxi.dart';
import '../models/chofer.dart';
import '../services/database_service.dart';

class TaxisScreen extends StatefulWidget {
  const TaxisScreen({super.key});

  @override
  State<TaxisScreen> createState() => _TaxisScreenState();
}

class _TaxisScreenState extends State<TaxisScreen> {
  List<Taxi> taxis = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTaxis();
  }

  Future<void> _loadTaxis() async {
    setState(() => isLoading = true);
    try {
      final data = await DatabaseService.getAll(DatabaseService.taxisBox);
      setState(() {
        taxis = data.map((e) => Taxi.fromMap(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error cargando taxis: $e');
      }
      setState(() => isLoading = false);
    }
  }

  Future<void> _showTaxiForm({Taxi? taxi}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TaxiFormScreen(taxi: taxi),
      ),
    );
    _loadTaxis();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Taxis'),
        backgroundColor: Colors.orange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : taxis.isEmpty
              ? const Center(child: Text('No hay taxis registrados'))
              : ListView.builder(
                  itemCount: taxis.length,
                  itemBuilder: (context, index) {
                    final taxi = taxis[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: taxi.estado == 'trabajando'
                              ? Colors.green
                              : Colors.grey,
                          child: Icon(
                            Icons.local_taxi,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          taxi.numeroTaxi,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(taxi.modelo),
                            Text('Placas: ${taxi.placas}'),
                            Text(
                              taxi.estado.toUpperCase(),
                              style: TextStyle(
                                color: taxi.estado == 'trabajando'
                                    ? Colors.green
                                    : Colors.grey,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (taxi.nombreChofer != null)
                              Text('Chofer: ${taxi.nombreChofer}'),
                            if (taxi.requiereServicio)
                              const Text(
                                '⚠️ Requiere servicio',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showTaxiForm(taxi: taxi),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showTaxiForm(),
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class TaxiFormScreen extends StatefulWidget {
  final Taxi? taxi;

  const TaxiFormScreen({super.key, this.taxi});

  @override
  State<TaxiFormScreen> createState() => _TaxiFormScreenState();
}

class _TaxiFormScreenState extends State<TaxiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _numeroTaxiController;
  late TextEditingController _modeloController;
  late TextEditingController _placasController;
  late TextEditingController _kmUltimoServicioController;
  String _estado = 'parado';
  String? _idChoferSeleccionado;
  String? _nombreChoferSeleccionado;
  DateTime? _ultimoServicio;
  List<Chofer> choferes = [];

  @override
  void initState() {
    super.initState();
    _numeroTaxiController = TextEditingController(
      text: widget.taxi?.numeroTaxi ?? '',
    );
    _modeloController = TextEditingController(text: widget.taxi?.modelo ?? '');
    _placasController = TextEditingController(text: widget.taxi?.placas ?? '');
    _kmUltimoServicioController = TextEditingController(
      text: widget.taxi?.kmUltimoServicio?.toString() ?? '',
    );
    _estado = widget.taxi?.estado ?? 'parado';
    _idChoferSeleccionado = widget.taxi?.idChofer;
    _nombreChoferSeleccionado = widget.taxi?.nombreChofer;
    _ultimoServicio = widget.taxi?.ultimoServicio;
    _loadChoferes();
  }

  Future<void> _loadChoferes() async {
    final data = await DatabaseService.getAll(DatabaseService.choferesBox);
    setState(() {
      choferes = data.map((e) => Chofer.fromMap(e)).toList();
    });
  }

  @override
  void dispose() {
    _numeroTaxiController.dispose();
    _modeloController.dispose();
    _placasController.dispose();
    _kmUltimoServicioController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _ultimoServicio ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _ultimoServicio = picked;
      });
    }
  }

  Future<void> _saveTaxi() async {
    if (_formKey.currentState!.validate()) {
      final taxi = Taxi(
        id: widget.taxi?.id ?? DatabaseService.generateId(),
        numeroTaxi: _numeroTaxiController.text,
        estado: _estado,
        modelo: _modeloController.text,
        placas: _placasController.text,
        idChofer: _idChoferSeleccionado,
        nombreChofer: _nombreChoferSeleccionado,
        ultimoServicio: _ultimoServicio,
        kmUltimoServicio: int.tryParse(_kmUltimoServicioController.text),
      );

      await DatabaseService.save(
        DatabaseService.taxisBox,
        taxi.id!,
        taxi.toMap(),
      );

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.taxi == null ? 'Nuevo Taxi' : 'Editar Taxi'),
        backgroundColor: Colors.orange,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _numeroTaxiController,
                  decoration: const InputDecoration(
                    labelText: 'Número de Taxi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.local_taxi),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el número de taxi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _estado,
                  decoration: const InputDecoration(
                    labelText: 'Estado del Taxi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.settings),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'trabajando', child: Text('Trabajando')),
                    DropdownMenuItem(value: 'parado', child: Text('Parado')),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _estado = value!;
                      if (_estado == 'parado') {
                        _idChoferSeleccionado = null;
                        _nombreChoferSeleccionado = null;
                      }
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _modeloController,
                  decoration: const InputDecoration(
                    labelText: 'Modelo del Taxi',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.directions_car),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el modelo';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _placasController,
                  decoration: const InputDecoration(
                    labelText: 'Número de Placas',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.confirmation_number),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese las placas';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                if (_estado == 'trabajando')
                  DropdownButtonFormField<String>(
                    value: _idChoferSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Chofer Asignado',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    items: choferes.map((chofer) {
                      return DropdownMenuItem(
                        value: chofer.id,
                        child: Text(chofer.nombre),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _idChoferSeleccionado = value;
                        _nombreChoferSeleccionado = choferes
                            .firstWhere((c) => c.id == value)
                            .nombre;
                      });
                    },
                    validator: _estado == 'trabajando'
                        ? (value) {
                            if (value == null || value.isEmpty) {
                              return 'Por favor seleccione un chofer';
                            }
                            return null;
                          }
                        : null,
                  ),
                if (_estado == 'trabajando') const SizedBox(height: 16),
                ListTile(
                  title: const Text('Último Servicio'),
                  subtitle: Text(
                    _ultimoServicio != null
                        ? DateFormat('dd/MM/yyyy').format(_ultimoServicio!)
                        : 'No registrado',
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _kmUltimoServicioController,
                  decoration: const InputDecoration(
                    labelText: 'KM del Último Servicio',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.speed),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _saveTaxi,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Taxi'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.orange,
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
