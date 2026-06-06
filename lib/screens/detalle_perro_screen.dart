import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme.dart';

class DetallePerroScreen extends StatefulWidget {
  final Perro perro;

  const DetallePerroScreen({super.key, required this.perro});

  @override
  State<DetallePerroScreen> createState() => _DetallePerroScreenState();
}

class _DetallePerroScreenState extends State<DetallePerroScreen> {
  List<HistorialClinico> _historial = [];
  bool _isLoadingHistorial = true;
  String? _historialError;

  @override
  void initState() {
    super.initState();
    _cargarHistorial();
  }

  Future<void> _cargarHistorial() async {
    if (widget.perro.id == null) return;
    
    setState(() {
      _isLoadingHistorial = true;
      _historialError = null;
    });

    try {
      final historial = await ApiService.getHistorialPorPerro(widget.perro.id!);
      setState(() {
        // Ordenar por fecha descendente (más recientes primero)
        historial.sort((a, b) {
          if (a.fecha == null) return 1;
          if (b.fecha == null) return -1;
          return b.fecha!.compareTo(a.fecha!);
        });
        _historial = historial;
        _isLoadingHistorial = false;
      });
    } catch (e) {
      setState(() {
        _historialError = 'Error al cargar el historial clínico de la mascota.';
        _isLoadingHistorial = false;
      });
    }
  }

  void _abrirFormularioConsulta() {
    final dialogFormKey = GlobalKey<FormState>();
    final pesoController = TextEditingController();
    final diagnosticoController = TextEditingController();
    final tratamientoController = TextEditingController();
    final observacionesController = TextEditingController();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false, // Evitar cerrar al hacer clic afuera mientras guarda
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Row(
                children: const [
                  Icon(Icons.add_moderator, color: customBlue),
                  SizedBox(width: 8),
                  Text('Nueva Consulta'),
                ],
              ),
              content: isSaving
                  ? const SizedBox(
                      height: 200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Guardando consulta médica...'),
                          ],
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      child: Form(
                        key: dialogFormKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Campo Peso
                            TextFormField(
                              controller: pesoController,
                              decoration: const InputDecoration(
                                labelText: 'Peso (kg)',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.monitor_weight_outlined),
                              ),
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              validator: (value) {
                                if (value != null && value.trim().isNotEmpty) {
                                  final peso = double.tryParse(value);
                                  if (peso == null || peso <= 0) {
                                    return 'Ingresa un peso positivo válido';
                                  }
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            // Campo Diagnóstico
                            TextFormField(
                              controller: diagnosticoController,
                              decoration: const InputDecoration(
                                labelText: 'Diagnóstico *',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.description_outlined),
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              maxLines: 2,
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'El diagnóstico es obligatorio';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            // Campo Tratamiento
                            TextFormField(
                              controller: tratamientoController,
                              decoration: const InputDecoration(
                                labelText: 'Tratamiento',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.medication_outlined),
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              maxLines: 2,
                            ),
                            const SizedBox(height: 12),
                            // Campo Observaciones
                            TextFormField(
                              controller: observacionesController,
                              decoration: const InputDecoration(
                                labelText: 'Observaciones',
                                border: OutlineInputBorder(),
                                prefixIcon: Icon(Icons.rate_review_outlined),
                              ),
                              textCapitalization: TextCapitalization.sentences,
                              maxLines: 3,
                            ),
                          ],
                        ),
                      ),
                    ),
              actions: isSaving
                  ? []
                  : [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (!dialogFormKey.currentState!.validate()) return;

                          setDialogState(() {
                            isSaving = true;
                          });

                          final nuevaConsulta = HistorialClinico(
                            perro: widget.perro.id!,
                            peso: pesoController.text.trim().isEmpty
                                ? null
                                : double.parse(pesoController.text.trim()),
                            diagnostico: diagnosticoController.text.trim(),
                            tratamiento: tratamientoController.text.trim().isEmpty
                                ? null
                                : tratamientoController.text.trim(),
                            observaciones: observacionesController.text.trim().isEmpty
                                ? null
                                : observacionesController.text.trim(),
                          );

                          try {
                            await ApiService.crearHistorial(nuevaConsulta);
                            Navigator.pop(dialogContext); // Cerrar diálogo
                            _cargarHistorial(); // Recargar historial clínico en segundo plano
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Consulta registrada con éxito'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                            }
                          } catch (e) {
                            setDialogState(() {
                              isSaving = false;
                            });
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Error al guardar consulta: $e'),
                                  backgroundColor: Colors.redAccent,
                                ),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(backgroundColor: customBlue),
                        child: const Text('Guardar', style: TextStyle(color: Colors.white)),
                      ),
                    ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtener datos del propietario poblados
    final propietario = widget.perro.propietario is Propietario
        ? widget.perro.propietario as Propietario
        : null;

    return Scaffold(
      appBar: AppBar(
        title: Text('Ficha de ${widget.perro.nombre}'),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. FICHA DE LA MASCOTA
            Card(
              margin: const EdgeInsets.all(16),
              color: customBlue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: customBlue.shade100,
                      child: const Icon(Icons.pets, size: 40, color: customBlue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.perro.nombre,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: customBlue,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Raza: ${widget.perro.raza}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                          Text(
                            'Edad: ${widget.perro.edad} ${widget.perro.edad == 1 ? "año" : "años"}',
                            style: const TextStyle(fontSize: 16, color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // 2. DATOS DEL PROPIETARIO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: const [
                          Icon(Icons.person, color: customBlue),
                          SizedBox(width: 8),
                          Text(
                            'Información del Dueño',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: customBlue,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      if (propietario == null) ...[
                        const Text(
                          'No se pudo recuperar la información del propietario.',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ] else ...[
                        _buildInfoRow(Icons.account_circle_outlined, 'Nombre', propietario.nombre),
                        _buildInfoRow(Icons.phone_outlined, 'Teléfono', propietario.telefono ?? 'No especificado'),
                        _buildInfoRow(Icons.email_outlined, 'Correo', propietario.correo ?? 'No especificado'),
                        _buildInfoRow(Icons.location_on_outlined, 'Dirección', propietario.direccion ?? 'No especificado'),
                      ]
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Título Sección Historial Clínico
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: const [
                  Icon(Icons.history, color: customBlue),
                  SizedBox(width: 8),
                  Text(
                    'Historial Clínico del Paciente',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: customBlue,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),

            // 3. SECCIÓN HISTORIAL CLÍNICO
            _isLoadingHistorial
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : _historialError != null
                    ? Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Text(
                          _historialError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : _historial.isEmpty
                        ? Padding(
                            padding: const EdgeInsets.all(32.0),
                            child: Column(
                              children: [
                                Icon(Icons.assignment_late_outlined, size: 50, color: Colors.grey[400]),
                                const SizedBox(height: 12),
                                Text(
                                  'Sin consultas registradas aún',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey[500],
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Usa el botón flotante (+) para agregar una consulta.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 13, color: Colors.grey[400]),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _historial.length,
                            itemBuilder: (context, index) {
                              final h = _historial[index];
                              // Formatear la fecha
                              final fechaString = h.fecha != null
                                  ? '${h.fecha!.day.toString().padLeft(2, '0')}/${h.fecha!.month.toString().padLeft(2, '0')}/${h.fecha!.year}'
                                  : 'Fecha desconocida';

                              return Card(
                                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(color: customBlue.shade50),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: customBlue.shade100,
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              fechaString,
                                              style: TextStyle(
                                                color: customBlue.shade900,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          if (h.peso != null)
                                            Text(
                                              'Peso: ${h.peso} kg',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black54,
                                              ),
                                            ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Diagnóstico:',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: customBlue.shade800,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        h.diagnostico,
                                        style: const TextStyle(fontSize: 15),
                                      ),
                                      if (h.tratamiento != null && h.tratamiento!.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        const Text(
                                          'Tratamiento:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.orange,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          h.tratamiento!,
                                          style: const TextStyle(fontSize: 15),
                                        ),
                                      ],
                                      if (h.observaciones != null && h.observaciones!.isNotEmpty) ...[
                                        const SizedBox(height: 10),
                                        const Text(
                                          'Observaciones:',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black54,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          h.observaciones!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontStyle: FontStyle.italic,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
            const SizedBox(height: 80), // Margen para no chocar con el FAB
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormularioConsulta,
        tooltip: 'Registrar Consulta',
        child: const Icon(Icons.add_moderator),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: customBlue.shade600),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }
}
