import 'dart:convert';
import 'package:http/http.dart' as http;

// 📍 URL base de tu API Next.js
const String baseUrl = 'http://10.0.2.2:3000/api/sync/rutas';

// Modelo de Ruta
class Ruta {
  final int id;
  final int origenId;
  final int destinoId;
  final String? origenNombre;
  final String? destinoNombre;
  final List<Map<String, double>> coordenadas;
  final double? distancia;
  final int? tiempoEstimado;
  final String? rutaOptima;
  final int? idUsuario;
  final int? idAula;

  Ruta({
    required this.id,
    required this.origenId,
    required this.destinoId,
    this.origenNombre,
    this.destinoNombre,
    required this.coordenadas,
    this.distancia,
    this.tiempoEstimado,
    this.rutaOptima,
    this.idUsuario,
    this.idAula,
  });

  factory Ruta.fromJson(Map<String, dynamic> json) {
    final coordsData = json['coordenadas'];
    final List<Map<String, double>> coords = [];

    // Manejar coordenadas (lista u objeto único)
    if (coordsData is List) {
      coords.addAll(
        coordsData.map<Map<String, double>>((e) {
          final lat = (e['lat'] ?? 0).toDouble();
          final lng = (e['lng'] ?? 0).toDouble();
          return {'lat': lat, 'lng': lng};
        }),
      );
    } else if (coordsData is Map<String, dynamic>) {
      coords.add({
        'lat': (coordsData['lat'] ?? 0).toDouble(),
        'lng': (coordsData['lng'] ?? 0).toDouble(),
      });
    }

    // Leer objetos anidados con nombres correctos
    final origen = json['origen'] as Map<String, dynamic>?;
    final destino = json['destino'] as Map<String, dynamic>?;

    return Ruta(
      id: json['id_ruta'] ?? 0,
      origenId: json['origen_id'] ?? origen?['id_aula'] ?? 0,
      destinoId: json['destino_id'] ?? destino?['id_aula'] ?? 0,
      origenNombre: origen?['nombre_aula'],
      destinoNombre: destino?['nombre_aula'],
      coordenadas: coords,
      distancia: (json['distancia'] ?? 0).toDouble(),
      tiempoEstimado: json['tiempo_estimado'] ?? 0,
      rutaOptima: json['ruta_optima'] ?? '',
      idUsuario: json['id_usuario'] ?? 0,
      idAula: json['id_aula'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'origen_id': origenId,
      'destino_id': destinoId,
      'coordenadas': coordenadas,
      'distancia': distancia,
      'tiempo_estimado': tiempoEstimado,
      'ruta_optima': rutaOptima,
      'id_usuario': idUsuario,
      'id_aula': idAula,
    };
  }

  // 🔹 Método auxiliar para mostrar texto bonito
  String get descripcion =>
      '${origenNombre ?? "Aula $origenId"} → ${destinoNombre ?? "Aula $destinoId"}';
}

// Servicio API
class ApiService {
  // GET: Obtener todas las rutas
  static Future<List<Ruta>> getRutas() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200 || response.statusCode == 201) {
      final decoded = json.decode(response.body);

      if (decoded is List) {
        return decoded.map((json) => Ruta.fromJson(json)).toList();
      } else if (decoded is Map<String, dynamic>) {
        return [Ruta.fromJson(decoded)];
      } else {
        throw Exception('Formato de respuesta inesperado');
      }
    } else {
      throw Exception('Error al obtener rutas (status ${response.statusCode})');
    }
  }

  // POST: Agregar una nueva ruta
  static Future<Ruta> addRuta(Ruta ruta) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(ruta.toJson()),
    );

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final rutaJson = body['ruta'] ?? body;
      return Ruta.fromJson(rutaJson);
    } else {
      throw Exception('Error al agregar ruta (status ${response.statusCode})');
    }
  }

  // PUT: Actualizar ruta por id
  static Future<Ruta> updateRuta(int id, Ruta ruta) async {
    final url = '$baseUrl/$id';
    final response = await http.put(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(ruta.toJson()),
    );

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      final rutaJson = body['ruta'] ?? body;
      return Ruta.fromJson(rutaJson);
    } else {
      throw Exception(
        'Error al actualizar ruta (status ${response.statusCode})',
      );
    }
  }

  // DELETE: Eliminar ruta por id
  static Future<void> deleteRuta(int id) async {
    final url = '$baseUrl/$id';
    final response = await http.delete(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception('Error al eliminar ruta (status ${response.statusCode})');
    }
  }
}
