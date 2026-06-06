import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';

class PerroScreen extends StatefulWidget {
  const PerroScreen({super.key});

  @override
  State<PerroScreen> createState() => _PerroScreenState();
}

class _PerroScreenState extends State<PerroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _razaController = TextEditingController();
  final _edadController = TextEditingController();
  
  List<Propietario> _propietarios = [];
  Propietario? _propietarioSeleccionado;
  bool _isLoadingPropietarios = true;
  bool _isSaving = false;
  String? _propietariosError;

  @override
  void initState() {
    super.initState();
    _cargarPropietarios();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _razaController.dispose();
    _edadController.dispose();
    super.dispose();
  }

  Future<void> _cargarPropietarios() async {
    setState(() {
      _isLoadingPropietarios = true;
      _propietariosError = null;
    });

    try {
      final propietarios = await ApiService.getPropietarios();
      setState(() {
        _propietarios = propietarios;
        _isLoadingPropietarios = false;
      });
    } catch (e) {
      setState(() {
        _propietariosError = 'Error al cargar propietarios. Revisa la conexión.';
        _isLoadingPropietarios = false;
      });
    }
  }

  Future<void> _guardarPerro() async {
    if (!_formKey.currentState!.validate()) return;
    if (_propietarioSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecciona un propietario'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final nuevoPerro = Perro(
      nombre: _nombreController.text.trim(),
      raza: _razaController.text.trim(),
      edad: int.parse(_edadController.text.trim()),
      propietario: _propietarioSeleccionado!.id!, // Pasar la ID de MongoDB
    );

    try {
      await ApiService.crearPerro(nuevoPerro);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mascota registrada exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context); // Regresar a HomeScreen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al registrar mascota: ${e.toString().replaceAll('Exception: ', '')}'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Perro / Paciente'),
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Información de la Mascota',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: customBlue,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    // Campo Nombre del Perro
                    TextFormField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la Mascota',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.pets, color: customBlue),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'El nombre de la mascota es obligatorio';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Campo Raza
                    TextFormField(
                      controller: _razaController,
                      decoration: const InputDecoration(
                        labelText: 'Raza del Perro',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category, color: customBlue),
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La raza es obligatoria';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Campo Edad
                    TextFormField(
                      controller: _edadController,
                      decoration: const InputDecoration(
                        labelText: 'Edad (Años)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today, color: customBlue),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La edad es obligatoria';
                        }
                        final edad = int.tryParse(value);
                        if (edad == null || edad < 0) {
                          return 'Ingresa una edad válida (entero positivo)';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    // Selector de Propietario (Dropdown dinámico)
                    _isLoadingPropietarios
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: CircularProgressIndicator(),
                            ),
                          )
                        : _propietariosError != null
                            ? Column(
                                children: [
                                  Text(
                                    _propietariosError!,
                                    style: const TextStyle(color: Colors.red),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: _cargarPropietarios,
                                    child: const Text('Reintentar cargar dueños'),
                                  )
                                ],
                              )
                            : _propietarios.isEmpty
                                ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      const Card(
                                        color: Colors.amberAccent,
                                        child: Padding(
                                          padding: EdgeInsets.all(12.0),
                                          child: Text(
                                            'Atención: No hay propietarios registrados en el sistema. Debes registrar un propietario antes de guardar un perro.',
                                            style: TextStyle(fontWeight: FontWeight.bold),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      ElevatedButton.icon(
                                        onPressed: () async {
                                          await Navigator.pushNamed(context, '/registrar-propietario');
                                          _cargarPropietarios();
                                        },
                                        icon: const Icon(Icons.person_add),
                                        label: const Text('Registrar Propietario Ahora'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[800]),
                                      )
                                    ],
                                  )
                                : DropdownButtonFormField<Propietario>(
                                    value: _propietarioSeleccionado,
                                    decoration: const InputDecoration(
                                      labelText: 'Seleccionar Dueño / Propietario',
                                      border: OutlineInputBorder(),
                                      prefixIcon: Icon(Icons.person, color: customBlue),
                                    ),
                                    hint: const Text('Selecciona el dueño'),
                                    items: _propietarios.map((Propietario p) {
                                      return DropdownMenuItem<Propietario>(
                                        value: p,
                                        child: Text(p.nombre),
                                      );
                                    }).toList(),
                                    onChanged: (Propietario? val) {
                                      setState(() {
                                        _propietarioSeleccionado = val;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return 'Seleccionar un propietario es obligatorio';
                                      }
                                      return null;
                                    },
                                  ),
                    const SizedBox(height: 32),
                    // Botón Guardar
                    ElevatedButton.icon(
                      onPressed: _propietarios.isEmpty ? null : _guardarPerro,
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar Mascota', style: TextStyle(fontSize: 16)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: customBlue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
