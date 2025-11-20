import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import '../models/cliente.dart';
import '../services/database_service.dart';

class ClientesScreen extends StatefulWidget {
  const ClientesScreen({super.key});

  @override
  State<ClientesScreen> createState() => _ClientesScreenState();
}

class _ClientesScreenState extends State<ClientesScreen> {
  List<Cliente> clientes = [];
  List<Cliente> clientesFiltrados = [];
  bool isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadClientes();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadClientes() async {
    setState(() => isLoading = true);
    try {
      final data = await DatabaseService.getAll(DatabaseService.clientesBox);
      setState(() {
        clientes = data.map((e) => Cliente.fromMap(e)).toList();
        clientesFiltrados = clientes;
        isLoading = false;
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error cargando clientes: $e');
      }
      setState(() => isLoading = false);
    }
  }

  void _filterClientes(String query) {
    setState(() {
      if (query.isEmpty) {
        clientesFiltrados = clientes;
      } else {
        clientesFiltrados = clientes.where((cliente) {
          final nombreLower = cliente.nombre.toLowerCase();
          final taxiLower = cliente.numeroTaxi?.toLowerCase() ?? '';
          final queryLower = query.toLowerCase();
          return nombreLower.contains(queryLower) ||
              taxiLower.contains(queryLower);
        }).toList();
      }
    });
  }

  Future<void> _showClienteForm({Cliente? cliente}) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClienteFormScreen(cliente: cliente),
      ),
    );
    _loadClientes();
  }

  Future<void> _showClienteDetail(Cliente cliente) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClienteDetailScreen(cliente: cliente),
      ),
    );
    _loadClientes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Clientes'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre o número de taxi',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _filterClientes('');
                        },
                      )
                    : null,
              ),
              onChanged: _filterClientes,
            ),
          ),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : clientesFiltrados.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              size: 64,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _searchController.text.isNotEmpty
                                  ? 'No se encontró el cliente'
                                  : 'No hay clientes registrados',
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.grey,
                              ),
                            ),
                            if (_searchController.text.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 16),
                                child: ElevatedButton.icon(
                                  onPressed: () => _showClienteForm(),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Agregar Cliente'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: clientesFiltrados.length,
                        itemBuilder: (context, index) {
                          final cliente = clientesFiltrados[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: cliente.creditoActivo
                                    ? Colors.orange
                                    : Colors.green,
                                child: Icon(
                                  cliente.creditoActivo
                                      ? Icons.credit_card
                                      : Icons.check_circle,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                cliente.nombre,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (cliente.numeroTaxi != null)
                                    Text('Taxi: ${cliente.numeroTaxi}'),
                                  Text('Tel: ${cliente.telefono}'),
                                  if (cliente.creditoActivo)
                                    Text(
                                      'Saldo: \$${cliente.saldoPendiente.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        color: Colors.orange,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                ],
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () => _showClienteDetail(cliente),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showClienteForm(),
        backgroundColor: Colors.green,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class ClienteFormScreen extends StatefulWidget {
  final Cliente? cliente;

  const ClienteFormScreen({super.key, this.cliente});

  @override
  State<ClienteFormScreen> createState() => _ClienteFormScreenState();
}

class _ClienteFormScreenState extends State<ClienteFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombreController;
  late TextEditingController _numeroTaxiController;
  late TextEditingController _telefonoController;
  late TextEditingController _montoCreditoController;
  bool _creditoActivo = false;

  @override
  void initState() {
    super.initState();
    _nombreController = TextEditingController(
      text: widget.cliente?.nombre ?? '',
    );
    _numeroTaxiController = TextEditingController(
      text: widget.cliente?.numeroTaxi ?? '',
    );
    _telefonoController = TextEditingController(
      text: widget.cliente?.telefono ?? '',
    );
    _montoCreditoController = TextEditingController(
      text: widget.cliente?.montoCredito.toString() ?? '0',
    );
    _creditoActivo = widget.cliente?.creditoActivo ?? false;
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _numeroTaxiController.dispose();
    _telefonoController.dispose();
    _montoCreditoController.dispose();
    super.dispose();
  }

  Future<void> _saveCliente() async {
    if (_formKey.currentState!.validate()) {
      final cliente = Cliente(
        id: widget.cliente?.id ?? DatabaseService.generateId(),
        nombre: _nombreController.text,
        numeroTaxi: _numeroTaxiController.text.isEmpty
            ? null
            : _numeroTaxiController.text,
        telefono: _telefonoController.text,
        creditoActivo: _creditoActivo,
        montoCredito: double.tryParse(_montoCreditoController.text) ?? 0.0,
        abonos: widget.cliente?.abonos ?? [],
      );

      await DatabaseService.save(
        DatabaseService.clientesBox,
        cliente.id!,
        cliente.toMap(),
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
          widget.cliente == null ? 'Nuevo Cliente' : 'Editar Cliente',
        ),
        backgroundColor: Colors.green,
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
                    labelText: 'Nombre del Cliente',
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
                TextFormField(
                  controller: _numeroTaxiController,
                  decoration: const InputDecoration(
                    labelText: 'Número de Taxi (opcional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.local_taxi),
                  ),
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
                SwitchListTile(
                  title: const Text('¿Crédito Activo?'),
                  value: _creditoActivo,
                  onChanged: (value) {
                    setState(() {
                      _creditoActivo = value;
                    });
                  },
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: Colors.grey.shade400),
                  ),
                ),
                if (_creditoActivo) ...[
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _montoCreditoController,
                    decoration: const InputDecoration(
                      labelText: 'Monto del Crédito',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (_creditoActivo &&
                          (value == null || value.isEmpty)) {
                        return 'Por favor ingrese el monto del crédito';
                      }
                      return null;
                    },
                  ),
                ],
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _saveCliente,
                  icon: const Icon(Icons.save),
                  label: const Text('Guardar Cliente'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: Colors.green,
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

class ClienteDetailScreen extends StatefulWidget {
  final Cliente cliente;

  const ClienteDetailScreen({super.key, required this.cliente});

  @override
  State<ClienteDetailScreen> createState() => _ClienteDetailScreenState();
}

class _ClienteDetailScreenState extends State<ClienteDetailScreen> {
  late Cliente cliente;

  @override
  void initState() {
    super.initState();
    cliente = widget.cliente;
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
                  cliente.abonos.add(
                    AbonoCliente(fechaAbono: fechaAbono, monto: monto),
                  );
                  
                  await DatabaseService.save(
                    DatabaseService.clientesBox,
                    cliente.id!,
                    cliente.toMap(),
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
        title: Text(cliente.nombre),
        backgroundColor: Colors.green,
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
                              cliente.nombre,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      if (cliente.numeroTaxi != null)
                        _buildInfoRow(
                          Icons.local_taxi,
                          'Taxi',
                          cliente.numeroTaxi!,
                        ),
                      _buildInfoRow(Icons.phone, 'Teléfono', cliente.telefono),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              if (cliente.creditoActivo) ...[
                Card(
                  color: Colors.orange.shade50,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Crédito Total:',
                              style: TextStyle(fontSize: 16),
                            ),
                            Text(
                              '\$${cliente.montoCredito.toStringAsFixed(2)}',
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
                              '\$${cliente.totalAbonado.toStringAsFixed(2)}',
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
                              '\$${cliente.saldoPendiente.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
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
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (cliente.abonos.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No hay abonos registrados'),
                    ),
                  )
                else
                  ...cliente.abonos.reversed.map((abono) => Card(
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
                            DateFormat('dd/MM/yyyy').format(abono.fechaAbono),
                          ),
                        ),
                      )),
              ] else ...[
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        'Este cliente no tiene crédito activo',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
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
          Icon(icon, color: Colors.green, size: 20),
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
