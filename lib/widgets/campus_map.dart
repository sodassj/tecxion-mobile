import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class CampusMapWidget extends StatefulWidget {
  const CampusMapWidget({super.key});

  @override
  State<CampusMapWidget> createState() => _CampusMapWidgetState();
}

class _CampusMapWidgetState extends State<CampusMapWidget> {
  // 📍 Coordenadas de Tecsup Santa Anita
  final LatLng _tecsupLocation = const LatLng(-12.0454831, -76.9523000);
  LatLng _mapCenter = const LatLng(-12.0454831, -76.9523000);

  // 📍 Posición del estudiante
  LatLng? _currentPosition;

  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  final String accessToken =
      'pk.eyJ1Ijoic29kYXNzaiIsImEiOiJjbWZ6czEzYXcwNXlzMm1vanptejI2ZjR2In0.k_BaG3BpPmZxh8MFThhCFQ';

  // 📍 Lista de salones
  final List<Map<String, dynamic>> _salones = [
    {
      'name': 'Salón A101',
      'desc': 'Salón de informática básica',
      'location': LatLng(-12.0447000, -76.9520000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Salón B201',
      'desc': 'Laboratorio de electrónica',
      'location': LatLng(-12.0451000, -76.9528000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Salón C301',
      'desc': 'Aula de programación avanzada',
      'location': LatLng(-12.0443000, -76.9526000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Biblioteca',
      'desc': 'Biblioteca central del campus',
      'location': LatLng(-12.0449000, -76.9529000),
      'image': 'assets/images/biblioteca.png',
    },
    {
      'name': 'Cafetería',
      'desc': 'Zona de descanso y comida',
      'location': LatLng(-12.0448000, -76.9515000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Estacionamiento',
      'desc': 'Zona de parqueo',
      'location': LatLng(-12.0453000, -76.9530000),
      'image': 'assets/images/estacionamiento.png',
    },
    {
      'name': 'Auditorio',
      'desc': 'Espacio para conferencias y charlas',
      'location': LatLng(-12.0445000, -76.9532000),
      'image': 'assets/images/auditorio.png',
    },
    {
      'name': 'Polideportivo',
      'desc': 'Área deportiva y de recreación',
      'location': LatLng(-12.0440000, -76.9530000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Administración',
      'desc': 'Oficinas administrativas del campus',
      'location': LatLng(-12.044296, -76.952877),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Laboratorio de Robótica',
      'desc': 'Laboratorio especializado en proyectos de robótica',
      'location': LatLng(-12.0442000, -76.9523000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Enfermería',
      'desc': 'Centro de atención médica',
      'location': LatLng(-12.0446000, -76.9516000),
      'image': 'assets/images/polideportivo.png',
    },
  ];

  // 📍 Polyline de ruta
  List<LatLng> _polylinePoints = [];

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  // ✅ Obtener ubicación en tiempo real
  Future<void> _getCurrentLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }
    if (permission == LocationPermission.deniedForever) return;

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5,
      ),
    ).listen((Position position) {
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
    });
  }

  // 🔹 Buscador híbrido: coordenadas, salones o Mapbox
  void _searchLocation(String query) {
    query = query.trim();

    // 1️⃣ Coordenadas: lat, lng
    final parts = query.split(',');
    if (parts.length == 2) {
      try {
        final lat = double.parse(parts[0].trim());
        final lng = double.parse(parts[1].trim());
        final newPosition = LatLng(lat, lng);

        setState(() {
          _mapCenter = newPosition;
          _currentPosition = newPosition;
        });
        _mapController.move(newPosition, 17);
        return;
      } catch (e) {}
    }

    // 2️⃣ Buscar por nombre de salón
    final salonEncontrado = _salones.firstWhere(
      (s) => s['name'].toString().toLowerCase().contains(query.toLowerCase()),
      orElse: () => {},
    );

    if (salonEncontrado.isNotEmpty) {
      final LatLng destino = salonEncontrado['location'];
      setState(() {
        _mapCenter = destino;
        _currentPosition = destino;
      });
      _mapController.move(destino, 17);
      return;
    }

    // 3️⃣ Si no es coordenada ni salón → usar Mapbox Geocoding
    _searchLocationWithMapbox(query);
  }

  Future<void> _searchLocationWithMapbox(String query) async {
    final url =
        'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json?access_token=$accessToken&limit=1';
    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['features'] != null && data['features'].isNotEmpty) {
        final coords = data['features'][0]['center'];
        final double lng = coords[0];
        final double lat = coords[1];

        setState(() {
          _mapCenter = LatLng(lat, lng);
        });

        _mapController.move(_mapCenter, 17);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ubicación no encontrada')),
        );
      }
    }
  }

  // ✅ Generar ruta
  Future<void> _generarRuta(Map<String, dynamic> salon) async {
    LatLng start = _currentPosition ?? _tecsupLocation;
    LatLng destino = salon['location'];

    final coordinates =
        "${start.longitude},${start.latitude};${destino.longitude},${destino.latitude}";

    final url =
        "https://api.mapbox.com/directions/v5/mapbox/walking/$coordinates?geometries=geojson&access_token=$accessToken";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      if (data['routes'] != null && data['routes'].isNotEmpty) {
        final route = data['routes'][0];
        final coords = route['geometry']['coordinates'];
        final List<LatLng> ruta = coords
            .map<LatLng>((c) => LatLng(c[1], c[0]))
            .toList();

        // Distancia y duración
        final double distanciaMetros = route['distance'];
        final double duracionMin = route['duration'] / 60;
        String distanciaTexto = distanciaMetros < 1000
            ? "${distanciaMetros.toStringAsFixed(0)} m"
            : "${(distanciaMetros / 1000).toStringAsFixed(2)} km";

        setState(() {
          _polylinePoints = ruta;
        });

        // Ajustar cámara
        final bounds = LatLngBounds.fromPoints(ruta);
        _mapController.fitBounds(
          bounds,
          options: const FitBoundsOptions(padding: EdgeInsets.all(40)),
        );

        // Animar estudiante
        _moverEstudiantePorRuta(ruta);

        // Mostrar info
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(salon['name']),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(salon['image'], fit: BoxFit.cover, height: 150),
                const SizedBox(height: 12),
                Text(salon['desc']),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.straighten, color: Colors.blue),
                    const SizedBox(width: 8),
                    Text("Distancia: $distanciaTexto"),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.directions_walk, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      "Tiempo estimado: ${duracionMin.toStringAsFixed(1)} min",
                    ),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
    }
  }

  // ✅ Animar estudiante
  Future<void> _moverEstudiantePorRuta(List<LatLng> ruta) async {
    for (final punto in ruta) {
      await Future.delayed(const Duration(milliseconds: 500));
      setState(() {
        _currentPosition = punto;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
        title: const Text('Mapa de Tecsup'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 6.0),
            child: TextField(
              controller: _searchController,
              onSubmitted: _searchLocation,
              decoration: InputDecoration(
                hintText: 'Buscar salón, coordenadas o dirección...',
                filled: true,
                fillColor: Colors.white,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _searchLocation(_searchController.text),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          center: _currentPosition ?? _mapCenter,
          zoom: 17,
          maxZoom: 25,
          minZoom: 5,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://api.mapbox.com/styles/v1/{id}/tiles/{z}/{x}/{y}?access_token={accessToken}",
            additionalOptions: {
              'accessToken': accessToken,
              'id': 'mapbox/streets-v12',
            },
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: _polylinePoints,
                strokeWidth: 4,
                color: Colors.blue,
              ),
            ],
          ),
          MarkerLayer(
            markers: [
              // Tecsup
              Marker(
                point: _tecsupLocation,
                width: 60,
                height: 60,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: const Text('TECSUP Santa Anita'),
                        content: Image.asset(
                          'assets/images/tecsup_entrada1.png',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cerrar'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Icon(Icons.school, color: Colors.red, size: 40),
                ),
              ),
              // Salones
              for (var salon in _salones)
                Marker(
                  point: salon['location'],
                  width: 60,
                  height: 60,
                  child: GestureDetector(
                    onTap: () {
                      _generarRuta(salon);
                    },
                    child: const Icon(
                      Icons.location_city,
                      color: Colors.orange,
                      size: 35,
                    ),
                  ),
                ),
              // Estudiante
              if (_currentPosition != null)
                Marker(
                  point: _currentPosition!,
                  width: 60,
                  height: 60,
                  child: const Icon(
                    Icons.person_pin_circle,
                    color: Colors.blue,
                    size: 40,
                  ),
                ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          if (_currentPosition != null) {
            _mapController.move(_currentPosition!, 17);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ubicación no disponible todavía')),
            );
          }
        },
        child: const Icon(Icons.my_location),
      ),
    );
  }
}
