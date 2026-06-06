import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/perro_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Perro> _perros = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _cargarPerros();
  }

  Future<void> _cargarPerros() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final perros = await ApiService.getPerros();
      setState(() {
        _perros = perros;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'No se pudo conectar a la API. Verifica que el servidor backend esté corriendo y que la URL base en api_service.dart sea correcta.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pacientes Veterinarios'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualizar',
            onPressed: _cargarPerros,
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.local_hospital,
                    color: Colors.white,
                    size: 48,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'Clínica Veterinaria',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home, color: Theme.of(context).colorScheme.primary),
              title: const Text('Listado de Perros'),
              onTap: () {
                Navigator.pop(context); // Cerrar Drawer
              },
            ),
            ListTile(
              leading: Icon(Icons.person_add, color: Theme.of(context).colorScheme.primary),
              title: const Text('Registrar Propietario'),
              onTap: () async {
                Navigator.pop(context); // Cerrar Drawer
                await Navigator.pushNamed(context, '/registrar-propietario');
                _cargarPerros(); // Recargar listado al volver
              },
            ),
            ListTile(
              leading: Icon(Icons.playlist_add, color: Theme.of(context).colorScheme.primary),
              title: const Text('Registrar Perro'),
              onTap: () async {
                Navigator.pop(context); // Cerrar Drawer
                await Navigator.pushNamed(context, '/registrar-perro');
                _cargarPerros(); // Recargar listado al volver
              },
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.wifi_off,
                          color: Colors.redAccent,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _cargarPerros,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar Conexión'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context).colorScheme.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : _perros.isEmpty
                  ? Center(
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: Padding(
                          padding: const EdgeInsets.all(32.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.pets_outlined,
                                size: 80,
                                color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'No hay pacientes registrados',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Usa el menú lateral (Drawer) para registrar a un propietario primero, y luego agregar a su mascota.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 14, color: Colors.grey),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton(
                                onPressed: _cargarPerros,
                                child: const Text('Actualizar'),
                              )
                            ],
                          ),
                        ),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _cargarPerros,
                      color: Theme.of(context).colorScheme.primary,
                      child: ListView.builder(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount: _perros.length,
                        itemBuilder: (context, index) {
                          return PerroCard(
                            perro: _perros[index],
                            onRefresh: _cargarPerros,
                          );
                        },
                      ),
                    ),
    );
  }
}
