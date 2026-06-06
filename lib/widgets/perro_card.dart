import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../screens/detalle_perro_screen.dart';

class PerroCard extends StatelessWidget {
  final Perro perro;
  final VoidCallback? onRefresh;

  const PerroCard({
    super.key,
    required this.perro,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.15),
          child: Icon(
            Icons.pets,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        title: Text(
          perro.nombre,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Text(
          'Raza: ${perro.raza} • Edad: ${perro.edad} ${perro.edad == 1 ? "año" : "años"}',
          style: TextStyle(color: Colors.grey[700]),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: Theme.of(context).colorScheme.primary,
        ),
        onTap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetallePerroScreen(perro: perro),
            ),
          );
          if (onRefresh != null) {
            onRefresh!(); // Recargar la lista principal al regresar
          }
        },
      ),
    );
  }
}
