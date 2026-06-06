import 'dart:convert';
import 'package:http/http.dart' as http;

// NOTA: Si usas el emulador de Android, usa 'http://10.0.2.2:3000/api'.
// Si usas iOS Simulator, la Web, o un dispositivo real en la misma red, usa tu IP local o localhost.
const String baseUrl = "http://10.15.7.125:3000/api";

class Propietario {
  final String? id;
  final String nombre;
  final String? telefono;
  final String? direccion;
  final String? correo;

  Propietario({
    this.id,
    required this.nombre,
    this.telefono,
    this.direccion,
    this.correo,
  });

  factory Propietario.fromJson(Map<String, dynamic> json) {
    return Propietario(
      id: json['_id'],
      nombre: json['nombre'] ?? '',
      telefono: json['telefono'],
      direccion: json['direccion'],
      correo: json['correo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'nombre': nombre,
      if (telefono != null) 'telefono': telefono,
      if (direccion != null) 'direccion': direccion,
      if (correo != null) 'correo': correo,
    };
  }
}

class Perro {
  final String? id;
  final String nombre;
  final String raza;
  final int edad;
  final dynamic propietario; // Puede ser un objeto Propietario o un String ID

  Perro({
    this.id,
    required this.nombre,
    required this.raza,
    required this.edad,
    required this.propietario,
  });

  factory Perro.fromJson(Map<String, dynamic> json) {
    return Perro(
      id: json['_id'],
      nombre: json['nombre'] ?? '',
      raza: json['raza'] ?? '',
      edad: json['edad'] is int ? json['edad'] : int.parse(json['edad'].toString()),
      propietario: json['propietario'] != null
          ? (json['propietario'] is Map<String, dynamic>
              ? Propietario.fromJson(json['propietario'])
              : json['propietario'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'nombre': nombre,
      'raza': raza,
      'edad': edad,
      'propietario': propietario is Propietario ? (propietario as Propietario).id : propietario,
    };
  }
}

class HistorialClinico {
  final String? id;
  final String perro;
  final DateTime? fecha;
  final double? peso;
  final String diagnostico;
  final String? tratamiento;
  final String? observaciones;

  HistorialClinico({
    this.id,
    required this.perro,
    this.fecha,
    this.peso,
    required this.diagnostico,
    this.tratamiento,
    this.observaciones,
  });

  factory HistorialClinico.fromJson(Map<String, dynamic> json) {
    return HistorialClinico(
      id: json['_id'],
      perro: json['perro'] is Map ? json['perro']['_id'] : json['perro'].toString(),
      fecha: json['fecha'] != null ? DateTime.parse(json['fecha']) : null,
      peso: json['peso'] != null ? double.tryParse(json['peso'].toString()) : null,
      diagnostico: json['diagnostico'] ?? '',
      tratamiento: json['tratamiento'],
      observaciones: json['observaciones'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) '_id': id,
      'perro': perro,
      if (fecha != null) 'fecha': fecha!.toIso8601String(),
      if (peso != null) 'peso': peso,
      'diagnostico': diagnostico,
      if (tratamiento != null) 'tratamiento': tratamiento,
      if (observaciones != null) 'observaciones': observaciones,
    };
  }
}

class ApiService {
  // GET /api/perros
  static Future<List<Perro>> getPerros() async {
    final response = await http.get(Uri.parse('$baseUrl/perros'));
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Perro.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Fallo al cargar la lista de perros');
    }
  }

  // POST /api/perros
  static Future<Perro> crearPerro(Perro perro) async {
    final response = await http.post(
      Uri.parse('$baseUrl/perros'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(perro.toJson()),
    );
    if (response.statusCode == 201) {
      return Perro.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al registrar el perro');
    }
  }

  // GET /api/propietarios
  static Future<List<Propietario>> getPropietarios() async {
    final response = await http.get(Uri.parse('$baseUrl/propietarios'));
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Propietario.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Fallo al cargar los propietarios');
    }
  }

  // POST /api/propietarios
  static Future<Propietario> crearPropietario(Propietario propietario) async {
    final response = await http.post(
      Uri.parse('$baseUrl/propietarios'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(propietario.toJson()),
    );
    if (response.statusCode == 201) {
      return Propietario.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al registrar el propietario');
    }
  }

  // GET /api/historial/:id
  static Future<List<HistorialClinico>> getHistorialPorPerro(String perroId) async {
    final response = await http.get(Uri.parse('$baseUrl/historial/$perroId'));
    if (response.statusCode == 200) {
      final List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => HistorialClinico.fromJson(item as Map<String, dynamic>)).toList();
    } else {
      throw Exception('Error al obtener el historial clínico');
    }
  }

  // POST /api/historial
  static Future<HistorialClinico> crearHistorial(HistorialClinico historial) async {
    final response = await http.post(
      Uri.parse('$baseUrl/historial'),
      headers: {'Content-Type': 'application/json; charset=utf-8'},
      body: jsonEncode(historial.toJson()),
    );
    if (response.statusCode == 201) {
      return HistorialClinico.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Error al guardar la consulta médica');
    }
  }
}
