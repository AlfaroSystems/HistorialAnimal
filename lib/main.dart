import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'screens/propietario_screen.dart';
import 'screens/perro_screen.dart';

import 'theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Clínica Veterinaria',
      debugShowCheckedModeBanner: false,
      theme: getAppTheme(),
      home: const HomeScreen(),
      routes: {
        '/home': (context) => const HomeScreen(),
        '/registrar-propietario': (context) => const PropietarioScreen(),
        '/registrar-perro': (context) => const PerroScreen(),
      },
    );
  }
}
