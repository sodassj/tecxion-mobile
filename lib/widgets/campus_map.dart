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

class _CampusMapWidgetState extends State<CampusMapWidget>
    with TickerProviderStateMixin {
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
      'name': 'Pabellón 6B',
      'desc': 'Salón de informática básica',
      'location': LatLng(-12.0447300, -76.9520000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Salón B201',
      'desc': 'Laboratorio de electrónica',
      'location': LatLng(-12.0451400, -76.9528000),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 8',
      'desc': 'Aula de programación avanzada',
      'location': LatLng(-12.0444000, -76.9525200),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Biblioteca',
      'desc': 'Biblioteca central del campus',
      'location': LatLng(-12.044980, -76.952839),
      'image': 'assets/images/biblioteca.png',
    },
    {
      'name': 'TECSUP Informes',
      'desc': 'Oficina de atención al estudiante',
      'location': LatLng(-12.04490, -76.951517),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Estacionamiento 1',
      'desc': 'Zona de parqueo',
      'location': LatLng(-12.045500, -76.953041),
      'image': 'assets/images/estacionamiento.png',
    },
    {
      'name': 'Auditorio',
      'desc': 'Espacio para conferencias y charlas',
      'location': LatLng(-12.0447400, -76.9527669),
      'image': 'assets/images/auditorio.png',
    },
    {
      'name': 'Pabellón 9',
      'desc': 'Área deportiva y de recreación',
      'location': LatLng(-12.0440500, -76.9532300),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 7',
      'desc': 'Laboratorio de redes y telecomunicaciones',
      'location': LatLng(-12.044450, -76.952877),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 8C',
      'desc': 'Laboratorio especializado en proyectos de robótica',
      'location': LatLng(-12.0443200, -76.9520490),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Comedor Estudiantil',
      'desc': 'Lugar para almorzar y socializar',
      'location': LatLng(-12.0449769, -76.9523972),
      'image': 'assets/images/polideportivo.png',
    },
    // 🔽 Aquí los 10 nuevos 🔽
    {
      'name': 'Pabellón 15',
      'desc': 'Laboratorio de Tecnología Digital',
      'location': LatLng(-12.0436100, -76.9531655),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'FAB LAB',
      'desc': 'Laboratorio de Fabricación Digital',
      'location': LatLng(-12.043717, -76.953365),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 10',
      'desc': 'Laboratorio de Innovación y Emprendimiento',
      'location': LatLng(-12.0438109, -76.9528887),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 4',
      'desc': 'Laboratorio de diseño mecánico',
      'location': LatLng(-12.0447061, -76.9532285),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 6A',
      'desc': 'LaboratorioS de ciencias básicas',
      'location': LatLng(-12.044712, -76.952494),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 16',
      'desc': 'Clases de gestión empresarial',
      'location': LatLng(-12.043440, -76.952950),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 11',
      'desc': 'Laboratorio de innovación tecnológica',
      'location': LatLng(-12.0436972, -76.9522100),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 12',
      'desc': 'Aulas de desarrollo de software',
      'location': LatLng(-12.0433000, -76.9523900),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Pabellón 13',
      'desc': 'Laboratorio de inteligencia artificial',
      'location': LatLng(-12.043000, -76.952388),
      'image': 'assets/images/polideportivo.png',
    },
    {
      'name': 'Polideportivo',
      'desc': 'Centro de investigación aplicada',
      'location': LatLng(-12.043900, -76.953700),
      'image': 'assets/images/polideportivo.png',
    },
  ];

  // 🔹 Funciones auxiliares para colores e iconos de los salones
  Color _getMarkerColor(String name) {
    String nameLower = name.toLowerCase();
    if (nameLower.contains('pabellón')) return Color(0xFF2196F3);
    if (nameLower.contains('biblioteca')) return Color(0xFF4CAF50);
    if (nameLower.contains('auditorio')) return Color(0xFF9C27B0);
    if (nameLower.contains('comedor')) return Color(0xFFFF9800);
    if (nameLower.contains('estacionamiento')) return Color(0xFF607D8B);
    if (nameLower.contains('informes')) return Color(0xFF3F51B5);
    return Color(0xFFF44336);
  }

  IconData _getMarkerIcon(String name) {
    String nameLower = name.toLowerCase();
    if (nameLower.contains('biblioteca')) return Icons.auto_stories;
    if (nameLower.contains('auditorio')) return Icons.theater_comedy;
    if (nameLower.contains('comedor')) return Icons.restaurant_menu;
    if (nameLower.contains('estacionamiento')) return Icons.local_parking;
    if (nameLower.contains('informes')) return Icons.info_outline;
    return Icons.location_on;
  }

  // 📍 Polyline de ruta
  List<LatLng> _polylinePoints = [];

  // Animación
  AnimationController? _animationController;
  Animation<LatLng>? _animation;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  @override
  void dispose() {
    _animationController?.dispose();
    super.dispose();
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

        // Notificación de inicio
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Rumbo a ${salon['name']} 🎯'),
            duration: const Duration(seconds: 2),
          ),
        );

        // Animación suave y alerta al llegar
        _moverEstudiantePorRuta(ruta, nombreDestino: salon['name']);

        // Mostrar info del salón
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

  // ✅ Animación optimizada del estudiante con TweenSequence
  Future<void> _moverEstudiantePorRuta(
    List<LatLng> ruta, {
    String? nombreDestino,
  }) async {
    if (ruta.isEmpty) return;

    _animationController?.dispose();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );

    // Crear TweenSequence
    List<TweenSequenceItem<LatLng>> items = [];
    for (int i = 0; i < ruta.length - 1; i++) {
      final start = ruta[i];
      final end = ruta[i + 1];
      items.add(
        TweenSequenceItem(
          tween: LatLngTween(begin: start, end: end),
          weight: 1,
        ),
      );
    }

    _animation =
        TweenSequence(items).animate(
          CurvedAnimation(parent: _animationController!, curve: Curves.linear),
        )..addListener(() {
          setState(() {
            _currentPosition = _animation!.value;
          });
        });

    await _animationController!.forward();

    // ✅ Al llegar al destino
    if (nombreDestino != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('¡Has llegado a $nombreDestino! 🎯'),
          duration: const Duration(seconds: 3),
        ),
      );

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Destino alcanzado'),
          content: Text('¡Has llegado a $nombreDestino!'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(100),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF0A2472)],
            ),
          ),
          child: SafeArea(
            child: Container(
              // 🔹 Añadido
              width:
                  double.infinity, // 🔹 Hace que el fondo cubra todo el ancho
              height:
                  double.infinity, // 🔹 Hace que el fondo cubra todo el alto
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  // 🔹 Mismo gradiente aplicado también aquí
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF1565C0),
                    Color(0xFF0D47A1),
                    Color(0xFF0A2472),
                  ],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Mapa de Tecsup',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 6.0,
                    ),
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: _searchLocation,
                      decoration: InputDecoration(
                        hintText: 'Buscar salón, coordenadas o pabellón...',
                        hintStyle: const TextStyle(color: Colors.black54),
                        filled: true,
                        fillColor: Colors.white,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.search, color: Colors.black87),
                          onPressed: () =>
                              _searchLocation(_searchController.text),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                ],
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
              // Tecsup - Marcador principal reducido
              Marker(
                point: _tecsupLocation,
                width: 30,
                height: 30,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: Row(
                          children: [
                            Icon(
                              Icons.school,
                              color: Colors.blueAccent,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Text('Entrada Principal'),
                          ],
                        ),
                        content: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            'assets/images/tecsup_entrada1.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.blueAccent,
                            ),
                            child: const Text('Cerrar'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blueAccent, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          spreadRadius: 1.5,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/images/tecsup_entrada1.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),

              // Salones - Marcadores mejorados con colores e íconos dinámicos
              for (int i = 0; i < _salones.length; i++)
                Marker(
                  point: _salones[i]['location'],
                  width: 35,
                  height: 55,
                  child: GestureDetector(
                    onTap: () => _generarRuta(_salones[i]),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 🔹 Círculo / Ícono dinámico
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                _getMarkerColor(_salones[i]['name']),
                                _getMarkerColor(
                                  _salones[i]['name'],
                                ).withOpacity(0.8),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 6,
                                offset: Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Center(
                            child:
                                _salones[i]['name']
                                    .toString()
                                    .toLowerCase()
                                    .contains('pabellón')
                                ? Text(
                                    _salones[i]['name']
                                        .toString()
                                        .replaceAll(
                                          RegExp(
                                            r'pabellón',
                                            caseSensitive: false,
                                          ),
                                          '',
                                        )
                                        .trim(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  )
                                : Icon(
                                    _getMarkerIcon(_salones[i]['name']),
                                    color: Colors.white,
                                    size: 16,
                                  ),
                          ),
                        ),

                        const SizedBox(height: 2),
                      ],
                    ),
                  ),
                ),

              // Estudiante - Marcador reducido
              if (_currentPosition != null)
                Marker(
                  point: _currentPosition!,
                  width: 50,
                  height: 50,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                      ),
                      Container(
                        width: 35,
                        height: 35,
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                      ),
                      // Foto del estudiante
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.blueAccent,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.5),
                              spreadRadius: 1.5,
                              blurRadius: 6,
                              offset: Offset(0, 1.5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            'assets/images/boy.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ],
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

// Tween para LatLng (FlutterMap no tiene Tween nativo)
class LatLngTween extends Tween<LatLng> {
  LatLngTween({LatLng? begin, LatLng? end}) : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) => LatLng(
    lerpDouble(begin!.latitude, end!.latitude, t)!,
    lerpDouble(begin!.longitude, end!.longitude, t)!,
  );

  double? lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
