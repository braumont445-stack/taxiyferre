import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/chofer.dart';
import '../services/database_service.dart';

class ChoferesScreen extends StatefulWidget {
  const ChoferesScreen({super.key});

  @override
  State<ChoferesScreen> createState() => _ChoferesScreenState();
}

class _ChoferesScreenState extends State<ChoferesScreen> {
  List<Chofer> choferes = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadChoferes();
  }

  Future<void> _loadChoferes() async {
    setState(() => isLoading = true);
    try {
      final data = await DatabaseService.getAll(DatabaseService.choferesBox);
      setState(() {
        choferes = data.map((e) => Chofer.fromMap(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error cargando choferes: $e');
      }
      setState(() => isLoading = false);
    }
  }

  Future<void> _showChoferForm({Chofer? chofer}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChoferFormScreen(chofer: chofer),
      ),
    );
    _loadChoferes();
  }

  Future<void> _showChoferDetail(Chofer chofer) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChoferDetailScreen(chofer: chofer),
      ),
    );
    _loadChoferes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choferes'),
        backgroundColor: Colors.blue,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : choferes.isEmpty
              ? const Center(
                  child: Text('No hay choferes registrados'),
                )
              : ListView.builder(
                  itemCount: choferes.length,
                  itemBuilder: (context, index) {
                    final chofer = choferes[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: chofer.alCorriente
                              ? Colors.green
                              : Colors.red,
                          child: Icon(
                            chofer.alCorriente
                                ? Icons.check
                                : Icons.warning,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          chofer.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Taxi: ${chofer.numeroTaxi}'),
                            Text('Tel: ${chofer.telefono}'),
                            Text(
                              chofer.alCorriente
                                  ? 'Al corriente'
                                  : 'Adeudo: \$${chofer.saldoPendiente.toStringAsFixed(2)}',
                              style: TextStyle(
                                color: chofer.alCorriente
                                    ? Colors.green
                                    : Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showChoferDetail(chofer),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showChoferForm(),
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }
}

// Formulario para agregar/editar chofer
class ChoferFormScreen extends StatefulWidget {
  final Chofer? chofer;

  const ChoferFormScreen({super.key, this.chofer});

  @override
  State<ChoferFormScreen> createState() => _ChoferFormScreenState();
}

class _ChoferFormScreenState extends State<ChoferFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _numeroTaxiController;
  late TextEditingController _domicilioController;
  late TextEditingController _telefonoController;
  late TextEditingController _adeudoController;
  DateTime _fechaInicio = DateTime.now();

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(text: widget.chofer?.nombre ?? '');
    _numeroTaxiController = TextEditingController(text: widget.chofer?.numeroTaxi ?? '');
    _domicilioController = TextEditingController(text: widget.chofer?.domicilio ?? '');
    _telefonoController = TextEditingController(text: widget.chofer?.telefono ?? '');
    _adeudoController = TextEditingController(
      text: widget.chofer?.adeudo.toString() ?? '0',
    );
    _fechaInicio = widget.chofer?.fechaInicio ?? DateTime.now();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _numeroTaxiController.dispose();
    _domicilioController.dispose();
    _telefonoController.dispose();
    _adeudoController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _fechaInicio,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _fechaInicio) {
      setState(() {
        _fechaInicio = picked;
      });
    }
  }

  Future<void> _saveChofer() async {
    if (_formKey.currentState!.validate()) {
      final chofer = Chofer(
        id: widget.chofer?.id ?? DatabaseService.generateId(),
        nombre: _nombreController.text,
        fechaInicio: _fechaInicio,
        numeroTaxi: _numeroTaxiController.text,
        domicilio: _domicilioController.text,
        telefono: _telefonoController.text,
        adeudo: double.tryParse(_adeudoController.text) ?? 0.0,
        abonos: widget.chofer?.abonos ?? [],
        alCorriente: (double.tryParse(_adeudoController.text) ?? 0.0) == 0,
      );

      await DatabaseService.save(
        DatabaseService.choferesBox,
        chofer.id!,
        chofer.toMap(),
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
        title: Text(widget.chofer == null ? 'Nuevo Chofer' : 'Editar Chofer'),
        backgroundColor: Colors.blue,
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
                  controller: _nombreController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del Chofer',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el nombre';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('Fecha de Inicio'),
                  subtitle: Text(DateFormat('dd/MM/yyyy').format(_fechaInicio)),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () => _selectDate(context),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
                const SizedBox(height: 16),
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
                TextFormField(
                  controller: _domicilioController,
                  decoration: const InputDecoration(
                    labelText: 'Domicilio',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.home),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _telefonoController,
                  decoration: const InputDecoration(
                    labelText: 'Teléfono',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _adeudoController,
                  decoration: const InputDecoration(
                    labelText: 'Adeudo Total',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.attach_money),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _saveChofer,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Chofer'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.blue,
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

// Pantalla de detalle del chofer
class ChoferDetailScreen extends StatefulWidget {
  final Chofer chofer;

  const ChoferDetailScreen({super.key, required this.chofer});

  @override
  State<ChoferDetailScreen> createState() => _ChoferDetailScreenState();
}

class _ChoferDetailScreenState extends State<ChoferDetailScreen> {
  late Chofer chofer;

  @override
  void initState() {
    super.initState();
    chofer = widget.chofer;
  }

  Future<void> _addAbono() async {
    final TextEditingController montoController = TextEditingController();
    DateTime fechaAbono = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Registrar Abono'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Fecha del Abono'),
              subtitle: Text(DateFormat('dd/MM/yyyy').format(fechaAbono)),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: fechaAbono,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => fechaAbono = picked);
                }
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: montoController,
              decoration: const InputDecoration(
                labelText: 'Monto del Abono',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final monto = double.tryParse(montoController.text) ?? 0.0;
              if (monto > 0) {
                chofer.abonos.add(Abono(fecha: fechaAbono, monto: monto));
                chofer.alCorriente = chofer.saldoPendiente <= 0;
                
                await DatabaseService.save(
                  DatabaseService.choferesBox,
                  chofer.id!,
                  chofer.toMap(),
                );
                
                setState(() {});
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chofer.nombre),
        backgroundColor: Colors.blue,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.person, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              chofer.nombre,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.local_taxi, 'Taxi', chofer.numeroTaxi),
                      _buildInfoRow(Icons.calendar_today, 'Inicio',
                          DateFormat('dd/MM/yyyy').format(chofer.fechaInicio)),
                      _buildInfoRow(Icons.home, 'Domicilio', chofer.domicilio),
                      _buildInfoRow(Icons.phone, 'Teléfono', chofer.telefono),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: chofer.alCorriente ? Colors.green.shade50 : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Adeudo Total:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            '\$${chofer.adeudo.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total Abonado:',
                            style: TextStyle(fontSize: 16),
                          ),
                          Text(
                            '\$${chofer.totalAbonado.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Saldo Pendiente:',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${chofer.saldoPendiente.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: chofer.alCorriente ? Colors.green : Colors.red,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: chofer.alCorriente ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          chofer.alCorriente ? 'AL CORRIENTE' : 'CON ADEUDO',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Historial de Abonos',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _addAbono,
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar Abono'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (chofer.abonos.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No hay abonos registrados'),
                  ),
                )
              else
                ...chofer.abonos.reversed.map((abono) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(Icons.attach_money, color: Colors.white),
                        ),
                        title: Text(
                          '\$${abono.monto.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          DateFormat('dd/MM/yyyy').format(abono.fecha),
                        ),
                      ),
                    )),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 20),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}
