import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/proveedor.dart';
import '../services/database_service.dart';

class ProveedoresScreen extends StatefulWidget {
  const ProveedoresScreen({super.key});

  @override
  State<ProveedoresScreen> createState() => _ProveedoresScreenState();
}

class _ProveedoresScreenState extends State<ProveedoresScreen> {
  List<Proveedor> proveedores = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProveedores();
  }

  Future<void> _loadProveedores() async {
    setState(() => isLoading = true);
    try {
      final data = await DatabaseService.getAll(DatabaseService.proveedoresBox);
      setState(() {
        proveedores = data.map((e) => Proveedor.fromMap(e)).toList();
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error cargando proveedores: $e');
      }
      setState(() => isLoading = false);
    }
  }

  Future<void> _showProveedorForm({Proveedor? proveedor}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProveedorFormScreen(proveedor: proveedor),
      ),
    );
    _loadProveedores();
  }

  Future<void> _showProveedorDetail(Proveedor proveedor) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProveedorDetailScreen(proveedor: proveedor),
      ),
    );
    _loadProveedores();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Proveedores'),
        backgroundColor: Colors.purple,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : proveedores.isEmpty
              ? const Center(child: Text('No hay proveedores registrados'))
              : ListView.builder(
                  itemCount: proveedores.length,
                  itemBuilder: (context, index) {
                    final proveedor = proveedores[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: proveedor.tieneAdeudo
                              ? Colors.red
                              : Colors.green,
                          child: Icon(
                            proveedor.tieneAdeudo
                                ? Icons.warning
                                : Icons.check,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          proveedor.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Tel: ${proveedor.telefono}'),
                            if (proveedor.tieneAdeudo)
                              Text(
                                'Adeudo: \$${proveedor.saldoPendiente.toStringAsFixed(2)}',
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              )
                            else
                              const Text(
                                'Sin adeudos',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios),
                        onTap: () => _showProveedorDetail(proveedor),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProveedorForm(),
        backgroundColor: Colors.purple,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ProveedorFormScreen extends StatefulWidget {
  final Proveedor? proveedor;

  const ProveedorFormScreen({super.key, this.proveedor});

  @override
  State<ProveedorFormScreen> createState() => _ProveedorFormScreenState();
}

class _ProveedorFormScreenState extends State<ProveedorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _telefonoController;
  late TextEditingController _adeudoController;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(
      text: widget.proveedor?.nombre ?? '',
    );
    _telefonoController = TextEditingController(
      text: widget.proveedor?.telefono ?? '',
    );
    _adeudoController = TextEditingController(
      text: widget.proveedor?.adeudoTotal.toString() ?? '0',
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    _adeudoController.dispose();
    super.dispose();
  }

  Future<void> _saveProveedor() async {
    if (_formKey.currentState!.validate()) {
      final proveedor = Proveedor(
        id: widget.proveedor?.id ?? DatabaseService.generateId(),
        nombre: _nombreController.text,
        telefono: _telefonoController.text,
        adeudoTotal: double.tryParse(_adeudoController.text) ?? 0.0,
        fechaUltimoAdeudo: DateTime.now(),
        abonos: widget.proveedor?.abonos ?? [],
      );

      await DatabaseService.save(
        DatabaseService.proveedoresBox,
        proveedor.id!,
        proveedor.toMap(),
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
        title: Text(
          widget.proveedor == null ? 'Nuevo Proveedor' : 'Editar Proveedor',
        ),
        backgroundColor: Colors.purple,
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
                    labelText: 'Nombre del Proveedor',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el nombre';
                    }
                    return null;
                  },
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
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Por favor ingrese el teléfono';
                    }
                    return null;
                  },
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
                  onPressed: _saveProveedor,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Proveedor'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.purple,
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

class ProveedorDetailScreen extends StatefulWidget {
  final Proveedor proveedor;

  const ProveedorDetailScreen({super.key, required this.proveedor});

  @override
  State<ProveedorDetailScreen> createState() => _ProveedorDetailScreenState();
}

class _ProveedorDetailScreenState extends State<ProveedorDetailScreen> {
  late Proveedor proveedor;

  @override
  void initState() {
    super.initState();
    proveedor = widget.proveedor;
  }

  Future<void> _addAbono() async {
    final TextEditingController montoController = TextEditingController();
    DateTime fechaAbono = DateTime.now();

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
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
                    setDialogState(() => fechaAbono = picked);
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
                  proveedor.abonos.add(
                    AbonoProveedor(fecha: fechaAbono, monto: monto),
                  );
                  
                  await DatabaseService.save(
                    DatabaseService.proveedoresBox,
                    proveedor.id!,
                    proveedor.toMap(),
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(proveedor.nombre),
        backgroundColor: Colors.purple,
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
                          const Icon(Icons.business, size: 32),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              proveedor.nombre,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _buildInfoRow(Icons.phone, 'Teléfono', proveedor.telefono),
                      if (proveedor.fechaUltimoAdeudo != null)
                        _buildInfoRow(
                          Icons.calendar_today,
                          'Último Adeudo',
                          DateFormat('dd/MM/yyyy')
                              .format(proveedor.fechaUltimoAdeudo!),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                color: proveedor.tieneAdeudo
                    ? Colors.red.shade50
                    : Colors.green.shade50,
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
                            '\$${proveedor.adeudoTotal.toStringAsFixed(2)}',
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
                            '\$${proveedor.totalAbonado.toStringAsFixed(2)}',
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
                            '\$${proveedor.saldoPendiente.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: proveedor.tieneAdeudo
                                  ? Colors.red
                                  : Colors.green,
                            ),
                          ),
                        ],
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
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (proveedor.abonos.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text('No hay abonos registrados'),
                  ),
                )
              else
                ...proveedor.abonos.reversed.map((abono) => Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.green,
                          child: Icon(
                            Icons.attach_money,
                            color: Colors.white,
                          ),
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
          Icon(icon, color: Colors.purple, size: 20),
          const SizedBox(width: 12),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
