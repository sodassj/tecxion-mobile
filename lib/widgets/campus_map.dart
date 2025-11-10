import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../api_service.dart'; // 👈 Importar tu ApiService

// ============================================================================
// MODELO DE DATOS
// ============================================================================

class Classroom {
  final String name;
  final String description;
  final LatLng location;
  final String floor;
  final String? imagePath;

  Classroom({
    required this.name,
    required this.description,
    required this.location,
    required this.floor,
    this.imagePath,
  });
}

class CampusLocation {
  final String name;
  final String description;
  final LatLng location;
  final String imagePath;
  final LocationCategory category;
  final List<Classroom>? classrooms;

  CampusLocation({
    required this.name,
    required this.description,
    required this.location,
    required this.imagePath,
    required this.category,
    this.classrooms,
  });

  bool get hasClassrooms => classrooms != null && classrooms!.isNotEmpty;
}

enum LocationCategory {
  classroom,
  library,
  auditorium,
  cafeteria,
  parking,
  administration,
  sports,
  lab,
  entrance,
}

// ============================================================================
// SERVICIO DE UBICACIÓN
// ============================================================================
class LocationService {
  static Future<Position?> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return null;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return null;
    }
    if (permission == LocationPermission.deniedForever) return null;

    return await Geolocator.getCurrentPosition();
  }

  static Stream<Position> getPositionStream() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 1,
      ),
    );
  }
}

// ============================================================================
// SERVICIO DE RUTAS (MAPBOX)
// ============================================================================
class RouteService {
  final String accessToken;

  RouteService(this.accessToken);

  Future<RouteResult?> getRoute(LatLng start, LatLng end) async {
    final coordinates =
        "${start.longitude},${start.latitude};${end.longitude},${end.latitude}";
    final url =
        "https://api.mapbox.com/directions/v5/mapbox/walking/$coordinates?geometries=geojson&access_token=$accessToken";

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final route = data['routes'][0];
          final coords = route['geometry']['coordinates'];
          final List<LatLng> points = coords
              .map<LatLng>((c) => LatLng(c[1], c[0]))
              .toList();

          return RouteResult(
            points: points,
            distance: route['distance'],
            duration: route['duration'],
          );
        }
      }
    } catch (e) {
      debugPrint('Error getting route: $e');
    }
    return null;
  }

  Future<LatLng?> geocodeAddress(String query) async {
    final url =
        'https://api.mapbox.com/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json?access_token=$accessToken&limit=1';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['features'] != null && data['features'].isNotEmpty) {
          final coords = data['features'][0]['center'];
          return LatLng(coords[1], coords[0]);
        }
      }
    } catch (e) {
      debugPrint('Error geocoding: $e');
    }
    return null;
  }
}

class RouteResult {
  final List<LatLng> points;
  final double distance;
  final double duration;
  final String? origenNombre;
  final String? destinoNombre;

  RouteResult({
    required this.points,
    required this.distance,
    required this.duration,
    this.origenNombre,
    this.destinoNombre,
  });

  String get formattedDistance {
    return distance < 1000
        ? "${distance.toStringAsFixed(0)} m"
        : "${(distance / 1000).toStringAsFixed(2)} km";
  }

  String get formattedDuration {
    return "${(duration / 60).toStringAsFixed(1)} min";
  }
}

// ============================================================================
// UTILIDADES DE ESTILO
// ============================================================================
class LocationStyles {
  static Color getColorForCategory(LocationCategory category) {
    switch (category) {
      case LocationCategory.classroom:
        return const Color(0xFF2196F3);
      case LocationCategory.library:
        return const Color(0xFF4CAF50);
      case LocationCategory.auditorium:
        return const Color(0xFF9C27B0);
      case LocationCategory.cafeteria:
        return const Color(0xFFFFC107);
      case LocationCategory.parking:
        return const Color(0xFF607D8B);
      case LocationCategory.administration:
        return const Color(0xFF009688);
      case LocationCategory.sports:
        return const Color(0xFFCCCA3B);
      case LocationCategory.lab:
        return const Color(0xFF0494B8);
      case LocationCategory.entrance:
        return const Color(0xFFF44336);
    }
  }

  static IconData getIconForCategory(LocationCategory category) {
    switch (category) {
      case LocationCategory.classroom:
        return Icons.school;
      case LocationCategory.library:
        return Icons.auto_stories;
      case LocationCategory.auditorium:
        return Icons.theater_comedy;
      case LocationCategory.cafeteria:
        return Icons.coffee;
      case LocationCategory.parking:
        return Icons.local_parking;
      case LocationCategory.administration:
        return Icons.business_center;
      case LocationCategory.sports:
        return Icons.sports_soccer;
      case LocationCategory.lab:
        return Icons.science;
      case LocationCategory.entrance:
        return Icons.login;
    }
  }
}

// ============================================================================
// WIDGET PRINCIPAL
// ============================================================================
class CampusMapWidget extends StatefulWidget {
  // 🔥 Nuevo: recibir una ruta opcional desde otra página
  final Ruta? rutaInicial;

  const CampusMapWidget({super.key, this.rutaInicial});

  @override
  State<CampusMapWidget> createState() => _CampusMapWidgetState();
}

class _CampusMapWidgetState extends State<CampusMapWidget>
    with TickerProviderStateMixin {
  static const String _accessToken =
      'pk.eyJ1Ijoic29kYXNzaiIsImEiOiJjbWZ6czEzYXcwNXlzMm1vanptejI2ZjR2In0.k_BaG3BpPmZxh8MFThhCFQ';
  static const LatLng _tecsupLocation = LatLng(-12.0454519, -76.9523071);

  late final MapController _mapController;
  late final TextEditingController _searchController;
  late final RouteService _routeService;

  LatLng _mapCenter = _tecsupLocation;
  LatLng? _currentPosition;
  List<LatLng> _routePoints = [];
  CampusLocation? _selectedLocation;
  RouteResult? _currentRoute;
  bool _isNavigating = false;
  bool _showLocationsList = false;

  AnimationController? _smoothMoveController;
  Animation<LatLng>? _smoothMoveAnimation;

  late final List<CampusLocation> _locations;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _searchController = TextEditingController();
    _routeService = RouteService(_accessToken);
    _initializeLocations();
    _startLocationTracking();

    // 🔥 Si recibimos una ruta inicial, trazarla automáticamente
    if (widget.rutaInicial != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadRutaFromAPI(widget.rutaInicial!);
      });
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    _searchController.dispose();
    _smoothMoveController?.dispose();
    super.dispose();
  }

  // 🔥 NUEVA FUNCIÓN: Cargar ruta desde API
  Future<void> _loadRutaFromAPI(Ruta ruta) async {
    try {
      // Convertir coordenadas de la API a LatLng
      final points = ruta.coordenadas
          .map((coord) => LatLng(coord['lat']!, coord['lng']!))
          .toList();

      if (points.isEmpty) {
        _showErrorSnackbar('La ruta no tiene coordenadas válidas');
        return;
      }

      setState(() {
        _routePoints = points;
        _isNavigating = true;
        _currentRoute = RouteResult(
          points: points,
          distance: ruta.distancia ?? 0,
          duration: (ruta.tiempoEstimado ?? 0) * 60.0, // convertir min a seg
          origenNombre: ruta.origenNombre,
          destinoNombre: ruta.destinoNombre,
        );
      });

      // Ajustar vista para mostrar toda la ruta
      final bounds = LatLngBounds.fromPoints(points);
      _mapController.fitBounds(
        bounds,
        options: const FitBoundsOptions(padding: EdgeInsets.all(60)),
      );

      _showSuccessSnackbar(
        'Ruta cargada: ${ruta.origenNombre ?? "Origen"} → ${ruta.destinoNombre ?? "Destino"}',
      );
    } catch (e) {
      _showErrorSnackbar('Error al cargar la ruta: $e');
    }
  }

  void _initializeLocations() {
    _locations = [
      CampusLocation(
        name: 'Entrada Principal',
        description: 'Acceso principal al campus',
        location: const LatLng(-12.0454519, -76.9523071),
        imagePath: 'assets/images/tecsup_entrada1.png',
        category: LocationCategory.entrance,
      ),
      CampusLocation(
        name: 'Pabellón 6B',
        description: 'Salón de informática básica',
        location: const LatLng(-12.0447300, -76.9520000),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
        classrooms: [
          Classroom(
            name: 'Aula 6B-101',
            description: 'Laboratorio de Programación I',
            location: const LatLng(-12.0447280, -76.9520020),
            floor: '1er Piso',
          ),
          Classroom(
            name: 'Aula 6B-102',
            description: 'Laboratorio de Base de Datos',
            location: const LatLng(-12.0447290, -76.9520040),
            floor: '1er Piso',
          ),
          Classroom(
            name: 'Aula 6B-201',
            description: 'Laboratorio de Desarrollo Web',
            location: const LatLng(-12.0447310, -76.9520020),
            floor: '2do Piso',
          ),
          Classroom(
            name: 'Aula 6B-202',
            description: 'Laboratorio de Redes',
            location: const LatLng(-12.0447320, -76.9520040),
            floor: '2do Piso',
          ),
        ],
      ),
      CampusLocation(
        name: 'Administración',
        description: 'Administración y gestión académica',
        location: const LatLng(-12.0451400, -76.9528000),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.administration,
      ),
      CampusLocation(
        name: 'Pabellón 8',
        description: 'Aula de programación avanzada',
        location: const LatLng(-12.0444000, -76.9525200),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
        classrooms: [
          Classroom(
            name: 'Aula 8-101',
            description: 'Programación Avanzada',
            location: const LatLng(-12.0443980, -76.9525220),
            floor: '1er Piso',
          ),
          Classroom(
            name: 'Aula 8-102',
            description: 'Inteligencia Artificial',
            location: const LatLng(-12.0443990, -76.9525240),
            floor: '1er Piso',
          ),
          Classroom(
            name: 'Aula 8-201',
            description: 'Machine Learning',
            location: const LatLng(-12.0444010, -76.9525220),
            floor: '2do Piso',
          ),
        ],
      ),
      CampusLocation(
        name: 'Biblioteca',
        description: 'Biblioteca central del campus',
        location: const LatLng(-12.044980, -76.952839),
        imagePath: 'assets/images/biblioteca.png',
        category: LocationCategory.library,
      ),
      CampusLocation(
        name: 'TECSUP Informes',
        description: 'Oficina de atención al estudiante',
        location: const LatLng(-12.04490, -76.951517),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.administration,
      ),
      CampusLocation(
        name: 'Estacionamiento 1',
        description: 'Zona de parqueo',
        location: const LatLng(-12.0454873, -76.9531055),
        imagePath: 'assets/images/estacionamiento.png',
        category: LocationCategory.parking,
      ),
      CampusLocation(
        name: 'Estacionamiento 2',
        description: 'Zona de parqueo',
        location: const LatLng(-12.0450115, -76.9520135),
        imagePath: 'assets/images/estacionamiento.png',
        category: LocationCategory.parking,
      ),
      CampusLocation(
        name: 'Estacionamiento 3',
        description: 'Zona de parqueo',
        location: const LatLng(-12.0443716, -76.9517401),
        imagePath: 'assets/images/estacionamiento.png',
        category: LocationCategory.parking,
      ),
      CampusLocation(
        name: 'Cafeteria',
        description: 'Zona de alimentación',
        location: const LatLng(-12.0440494, -76.9521696),
        imagePath: 'assets/images/estacionamiento.png',
        category: LocationCategory.cafeteria,
      ),
      CampusLocation(
        name: 'Auditorio',
        description: 'Espacio para conferencias y charlas',
        location: const LatLng(-12.0447748, -76.9527703),
        imagePath: 'assets/images/auditorio.png',
        category: LocationCategory.auditorium,
      ),
      CampusLocation(
        name: 'Pabellón 9',
        description: 'Área deportiva y de recreación',
        location: const LatLng(-12.0440500, -76.9532300),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 7',
        description: 'Laboratorios de Software y Redes',
        location: const LatLng(-12.0444483, -76.9529576),
        imagePath: 'assets/images/pabellon7.png',
        category: LocationCategory.classroom,
        classrooms: [
          Classroom(
            name: 'Laboratorio 701',
            description: 'Laboratorio de Construcción y Pruebas de Software',
            location: const LatLng(-12.0444051, -76.9527207),
            floor: '1er Piso',
            imagePath: 'assets/images/lab701.png',
          ),
          Classroom(
            name: 'Laboratorio 702',
            description: 'Laboratorio de Redes y Telecomunicaciones',
            location: const LatLng(-12.0444040, -76.9527764),
            floor: '1er Piso',
            imagePath: 'assets/images/lab702.png',
          ),
          Classroom(
            name: 'Soporte Técnico',
            description: 'Soporte técnico para Tecnología Digital',
            location: const LatLng(-12.0444006, -76.9528246),
            floor: '1er Piso',
            imagePath: 'assets/images/lab7soportetec.png',
          ),
          Classroom(
            name: 'Sala de profesores',
            description: 'Sala de profesores de Tecnología Digital',
            location: const LatLng(-12.0443956, -76.9528653),
            floor: '1er Piso',
            imagePath: 'assets/images/lab7salaprofesores.png',
          ),
          Classroom(
            name: 'Laboratorio 703',
            description: 'Laboratorio de Desarrollo de Software',
            location: const LatLng(-12.0443933, -76.9529085),
            floor: '1er Piso',
            imagePath: 'assets/images/lab703.png',
          ),
          Classroom(
            name: 'Laboratorio 704',
            description:
                'Laboratorio de Desarrollo de Aplicaciones en Internet',
            location: const LatLng(-12.0443927, -76.9529655),
            floor: '1er Piso',
            imagePath: 'assets/images/lab704.png',
          ),
          Classroom(
            name: 'Laboratorio 705',
            description: 'Laboratorio de Redes',
            location: const LatLng(-12.0443899, -76.9530269),
            floor: '1er Piso',
            imagePath: 'assets/images/lab705.png',
          ),
          Classroom(
            name: 'Laboratorio 706',
            description:
                'Laboratorio de Desarrollo de Aplicaciones en Internet',
            location: const LatLng(-12.0443881, -76.9530917),
            floor: '1er Piso',
            imagePath: 'assets/images/lab706.png',
          ),
          Classroom(
            name: 'Laboratorio 707',
            description: 'Laboratorio de Desarrollo de Soluciones en la Nube',
            location: const LatLng(-12.0443873, -76.9531521),
            floor: '1er Piso',
            imagePath: 'assets/images/lab707.png',
          ),
        ],
      ),
      CampusLocation(
        name: 'Pabellón 8C',
        description: 'Laboratorio especializado en proyectos de robótica',
        location: const LatLng(-12.0442913, -76.9520392),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
        classrooms: [
          Classroom(
            name: 'Lab 8C-101',
            description: 'Robótica Básica',
            location: const LatLng(-12.0442893, -76.9520412),
            floor: '1er Piso',
          ),
          Classroom(
            name: 'Lab 8C-102',
            description: 'Mecatrónica',
            location: const LatLng(-12.0442903, -76.9520432),
            floor: '1er Piso',
          ),
        ],
      ),
      CampusLocation(
        name: 'Comedor Estudiantil',
        description: 'Lugar para almorzar y socializar',
        location: const LatLng(-12.0449769, -76.9523972),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.cafeteria,
      ),
      CampusLocation(
        name: 'Pabellón 15',
        description: 'Laboratorio de Tecnología Digital',
        location: const LatLng(-12.0435639, -76.9532106),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 14A',
        description: 'Laboratorio de Tecnología Digital',
        location: const LatLng(-12.0446683, -76.9514545),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 14B',
        description: 'Laboratorio de Tecnología Digital',
        location: const LatLng(-12.0444348, -76.9515661),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 14C',
        description: 'Laboratorio de Tecnología Digital',
        location: const LatLng(-12.0442359, -76.9516503),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 14D',
        description: 'Laboratorio de Tecnología Digital',
        location: const LatLng(-12.0438479, -76.9518001),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'FAB LAB',
        description: 'Laboratorio de Fabricación Digital',
        location: const LatLng(-12.043717, -76.953365),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.lab,
      ),
      CampusLocation(
        name: 'Pabellón 10',
        description: 'Laboratorio de Innovación y Emprendimiento',
        location: const LatLng(-12.0437476, -76.9528237),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 4',
        description: 'Laboratorio de diseño mecánico',
        location: const LatLng(-12.0447112, -76.9530311),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 6A',
        description: 'Laboratorios de ciencias básicas',
        location: const LatLng(-12.044712, -76.952494),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 16',
        description: 'Clases de gestión empresarial',
        location: const LatLng(-12.0434123, -76.9528124),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 11',
        description: 'Laboratorio de innovación tecnológica',
        location: const LatLng(-12.0437436, -76.9523946),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 12',
        description: 'Aulas de desarrollo de software',
        location: const LatLng(-12.0432485, -76.9523635),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Pabellón 13',
        description: 'Laboratorio de inteligencia artificial',
        location: const LatLng(-12.0430059, -76.9524111),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.classroom,
      ),
      CampusLocation(
        name: 'Polideportivo',
        description: 'Centro de investigación aplicada',
        location: const LatLng(-12.0438835, -76.9537440),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.sports,
      ),
      CampusLocation(
        name: 'Polideportivo 2',
        description: 'Centro de investigación aplicada',
        location: const LatLng(-12.0435638, -76.9536202),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.sports,
      ),
      CampusLocation(
        name: 'Polideportivo 3',
        description: 'Centro de investigación aplicada',
        location: const LatLng(-12.0435471, -76.9539534),
        imagePath: 'assets/images/polideportivo.png',
        category: LocationCategory.sports,
      ),
    ];
  }

  void _startLocationTracking() {
    LocationService.getPositionStream().listen((position) {
      if (mounted) {
        final newPosition = LatLng(position.latitude, position.longitude);

        if (_currentPosition != null) {
          _smoothTransition(_currentPosition!, newPosition);
        } else {
          setState(() {
            _currentPosition = newPosition;
          });
        }

        if (_isNavigating && _selectedLocation != null) {
          _checkArrival(newPosition);
        }
      }
    });
  }

  void _smoothTransition(LatLng from, LatLng to) {
    _smoothMoveController?.dispose();
    _smoothMoveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _smoothMoveAnimation =
        LatLngTween(begin: from, end: to).animate(
          CurvedAnimation(
            parent: _smoothMoveController!,
            curve: Curves.easeInOut,
          ),
        )..addListener(() {
          if (mounted) {
            setState(() {
              _currentPosition = _smoothMoveAnimation!.value;
            });
          }
        });

    _smoothMoveController!.forward();
  }

  void _checkArrival(LatLng currentPos) {
    if (_selectedLocation == null && _routePoints.isEmpty) return;

    final destination = _routePoints.isNotEmpty
        ? _routePoints.last
        : _selectedLocation!.location;

    final distance = _calculateDistance(currentPos, destination);

    if (distance < 10) {
      _stopNavigation();
      _showArrivalDialog(_currentRoute?.destinoNombre ?? 'Destino');
    }
  }

  double _calculateDistance(LatLng pos1, LatLng pos2) {
    return Geolocator.distanceBetween(
      pos1.latitude,
      pos1.longitude,
      pos2.latitude,
      pos2.longitude,
    );
  }

  Future<void> _searchLocation(String query) async {
    if (query.trim().isEmpty) return;

    final parts = query.split(',');
    if (parts.length == 2) {
      try {
        final lat = double.parse(parts[0].trim());
        final lng = double.parse(parts[1].trim());
        _moveToLocation(LatLng(lat, lng));
        return;
      } catch (_) {}
    }

    final location = _locations.firstWhere(
      (loc) => loc.name.toLowerCase().contains(query.toLowerCase()),
      orElse: () => _locations.first,
    );

    if (location != _locations.first) {
      _selectLocation(location);
      return;
    }

    _showLoadingSnackbar('Buscando ubicación...');
    final result = await _routeService.geocodeAddress(query);
    if (result != null) {
      _moveToLocation(result);
    } else {
      _showErrorSnackbar('Ubicación no encontrada');
    }
  }

  void _selectLocation(CampusLocation location) {
    setState(() {
      _selectedLocation = location;
      _mapCenter = location.location;
    });
    _mapController.move(location.location, 18);
    _showLocationDetails(location);
  }

  Future<void> _startNavigation(CampusLocation destination) async {
    final start = _currentPosition ?? _tecsupLocation;

    _showLoadingSnackbar('Calculando ruta...');

    final route = await _routeService.getRoute(start, destination.location);

    if (route == null) {
      _showErrorSnackbar('No se pudo calcular la ruta');
      return;
    }

    setState(() {
      _routePoints = route.points;
      _currentRoute = route;
      _isNavigating = true;
    });

    final bounds = LatLngBounds.fromPoints(route.points);
    _mapController.fitBounds(
      bounds,
      options: const FitBoundsOptions(padding: EdgeInsets.all(60)),
    );

    _showSuccessSnackbar('Navegación iniciada hacia ${destination.name}');
  }

  void _stopNavigation() {
    setState(() {
      _isNavigating = false;
      _routePoints.clear();
      _currentRoute = null;
    });
    _showInfoSnackbar('Navegación detenida');
  }

  void _moveToLocation(LatLng location) {
    setState(() {
      _mapCenter = location;
    });
    _mapController.move(location, 17);
  }

  void _centerOnCurrentLocation() {
    if (_currentPosition != null) {
      _mapController.move(_currentPosition!, 18);
    } else {
      _showErrorSnackbar('Ubicación no disponible');
    }
  }

  void _showLocationDetails(CampusLocation location) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _LocationDetailsSheet(
        location: location,
        currentRoute: _currentRoute,
        onNavigate: () {
          Navigator.pop(context);
          _startNavigation(location);
        },
        onClassroomSelected: (classroom) {
          Navigator.pop(context);
          _navigateToClassroom(location, classroom);
        },
      ),
    );
  }

  Future<void> _navigateToClassroom(
    CampusLocation pabellon,
    Classroom classroom,
  ) async {
    final start = _currentPosition ?? _tecsupLocation;

    _showLoadingSnackbar('Calculando ruta a ${classroom.name}...');

    final route = await _routeService.getRoute(start, classroom.location);

    if (route == null) {
      _showErrorSnackbar('No se pudo calcular la ruta');
      return;
    }

    setState(() {
      _routePoints = route.points;
      _currentRoute = route;
      _isNavigating = true;
      _selectedLocation = pabellon;
    });

    final bounds = LatLngBounds.fromPoints(route.points);
    _mapController.fitBounds(
      bounds,
      options: const FitBoundsOptions(padding: EdgeInsets.all(60)),
    );

    _showSuccessSnackbar('Navegación hacia ${classroom.name}');
  }

  void _showArrivalDialog(String locationName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 12),
            Text('¡Destino alcanzado!'),
          ],
        ),
        content: Text(
          '¡Has llegado a $locationName!',
          style: const TextStyle(fontSize: 16),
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

  void _showLoadingSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            const SizedBox(width: 16),
            Text(message),
          ],
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showInfoSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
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
              additionalOptions: const {
                'accessToken': _accessToken,
                'id': 'mapbox/streets-v12',
              },
            ),
            if (_routePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: _routePoints,
                    strokeWidth: 5,
                    color: Colors.blue,
                    borderColor: Colors.white,
                    borderStrokeWidth: 2,
                  ),
                ],
              ),
            MarkerLayer(
              markers: [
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
                            children: const [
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
                            offset: const Offset(0, 3),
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
                for (final location in _locations)
                  Marker(
                    point: location.location,
                    width: 25,
                    height: 45,
                    child: _LocationMarker(
                      location: location,
                      isSelected: _selectedLocation == location,
                      onTap: () => _selectLocation(location),
                    ),
                  ),
                if (_currentPosition != null)
                  Marker(
                    point: _currentPosition!,
                    width: 50,
                    height: 50,
                    child: _UserLocationMarker(),
                  ),
              ],
            ),
          ],
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _SearchHeader(
            controller: _searchController,
            onSearch: _searchLocation,
            onToggleList: () =>
                setState(() => _showLocationsList = !_showLocationsList),
          ),
        ),
        if (_isNavigating && _currentRoute != null)
          Positioned(
            bottom: 100,
            left: 16,
            right: 16,
            child: _NavigationPanel(
              route: _currentRoute!,
              onStop: _stopNavigation,
            ),
          ),
        Positioned(
          bottom: 20,
          right: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton(
                heroTag: 'location',
                onPressed: _centerOnCurrentLocation,
                backgroundColor: Colors.white,
                child: const Icon(Icons.my_location, color: Color(0xFF0D47A1)),
              ),
              const SizedBox(height: 12),
              if (_isNavigating)
                FloatingActionButton(
                  heroTag: 'stop',
                  onPressed: _stopNavigation,
                  backgroundColor: Colors.red,
                  child: const Icon(Icons.stop),
                ),
            ],
          ),
        ),
        if (_showLocationsList)
          Positioned(
            top: 140,
            left: 16,
            right: 16,
            bottom: 100,
            child: _LocationsList(
              locations: _locations,
              onSelect: (location) {
                setState(() => _showLocationsList = false);
                _selectLocation(location);
              },
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// WIDGETS PERSONALIZADOS
// ============================================================================

class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onSearch;
  final VoidCallback onToggleList;

  const _SearchHeader({
    required this.controller,
    required this.onSearch,
    required this.onToggleList,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0D47A1), Color(0xFF1565C0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.map, color: Colors.white, size: 28),
                const SizedBox(width: 12),
                const Text(
                  'Mapa Tecsup',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.list, color: Colors.white),
                  onPressed: onToggleList,
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              onSubmitted: onSearch,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                hintText: 'Buscar ubicación...',
                hintStyle: TextStyle(color: Colors.grey[600]),
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search, color: Color(0xFF0D47A1)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear, color: Colors.grey),
                  onPressed: () => controller.clear(),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationMarker extends StatelessWidget {
  final CampusLocation location;
  final bool isSelected;
  final VoidCallback onTap;

  const _LocationMarker({
    required this.location,
    required this.isSelected,
    required this.onTap,
  });

  String _extractNumber(String name) {
    final match = RegExp(r'(\d+[A-Z]?)', caseSensitive: false).firstMatch(name);
    return match?.group(0) ?? '';
  }

  bool _isPabellon(String name) {
    return name.toLowerCase().contains('pabellón');
  }

  @override
  Widget build(BuildContext context) {
    final color = LocationStyles.getColorForCategory(location.category);
    final icon = LocationStyles.getIconForCategory(location.category);
    final isPabellon = _isPabellon(location.name);
    final number = isPabellon ? _extractNumber(location.name) : '';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.8)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: isPabellon
              ? Text(
                  number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : Icon(icon, color: Colors.white, size: 16),
        ),
      ),
    );
  }
}

class _UserLocationMarker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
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
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.blueAccent, width: 3),
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.5),
                spreadRadius: 1.5,
                blurRadius: 6,
                offset: const Offset(0, 1.5),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset('assets/images/boy.png', fit: BoxFit.cover),
          ),
        ),
      ],
    );
  }
}

class _LocationDetailsSheet extends StatelessWidget {
  final CampusLocation location;
  final RouteResult? currentRoute;
  final VoidCallback onNavigate;
  final Function(Classroom)? onClassroomSelected;

  const _LocationDetailsSheet({
    required this.location,
    required this.currentRoute,
    required this.onNavigate,
    this.onClassroomSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Image.asset(
              location.imagePath,
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: LocationStyles.getColorForCategory(
                          location.category,
                        ).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        LocationStyles.getIconForCategory(location.category),
                        color: LocationStyles.getColorForCategory(
                          location.category,
                        ),
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            location.name,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            location.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (location.hasClassrooms) ...[
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.meeting_room,
                        color: Colors.grey[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Salones disponibles (${location.classrooms!.length})',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: location.classrooms!.length,
                      itemBuilder: (context, index) {
                        final classroom = location.classrooms![index];
                        return _ClassroomListItem(
                          classroom: classroom,
                          onTap: () => onClassroomSelected?.call(classroom),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                if (currentRoute != null && !location.hasClassrooms) ...[
                  const SizedBox(height: 20),
                  const Divider(),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.straighten,
                          label: 'Distancia',
                          value: currentRoute!.formattedDistance,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          icon: Icons.directions_walk,
                          label: 'Tiempo',
                          value: currentRoute!.formattedDuration,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onNavigate,
                    icon: const Icon(Icons.navigation),
                    label: Text(
                      location.hasClassrooms
                          ? 'Ir al Pabellón'
                          : 'Iniciar Navegación',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0D47A1),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 4,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ClassroomListItem extends StatelessWidget {
  final Classroom classroom;
  final VoidCallback onTap;

  const _ClassroomListItem({required this.classroom, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                classroom.imagePath ?? 'assets/images/default.png',
                width: 60,
                height: 60,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0D47A1).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.room,
                      color: Color(0xFF0D47A1),
                      size: 30,
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    classroom.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    classroom.description,
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    classroom.floor,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.navigation, color: Color(0xFF0D47A1), size: 20),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationPanel extends StatelessWidget {
  final RouteResult route;
  final VoidCallback onStop;

  const _NavigationPanel({required this.route, required this.onStop});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.navigation,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Navegando hacia',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    Text(
                      route.destinoNombre ?? 'Destino',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _NavigationStat(
                  icon: Icons.straighten,
                  value: route.formattedDistance,
                ),
              ),
              Container(
                width: 1,
                height: 30,
                color: Colors.white.withOpacity(0.3),
              ),
              Expanded(
                child: _NavigationStat(
                  icon: Icons.access_time,
                  value: route.formattedDuration,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onStop,
              icon: const Icon(Icons.stop),
              label: const Text('Detener Navegación'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavigationStat extends StatelessWidget {
  final IconData icon;
  final String value;

  const _NavigationStat({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 8),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _LocationsList extends StatelessWidget {
  final List<CampusLocation> locations;
  final Function(CampusLocation) onSelect;

  const _LocationsList({required this.locations, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF0D47A1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Row(
              children: const [
                Icon(Icons.location_on, color: Colors.white),
                SizedBox(width: 12),
                Text(
                  'Ubicaciones del Campus',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: locations.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (context, index) {
                final location = locations[index];
                return _LocationListItem(
                  location: location,
                  onTap: () => onSelect(location),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationListItem extends StatelessWidget {
  final CampusLocation location;
  final VoidCallback onTap;

  const _LocationListItem({required this.location, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = LocationStyles.getColorForCategory(location.category);
    final icon = LocationStyles.getIconForCategory(location.category);

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    location.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    location.description,
                    style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// TWEEN PERSONALIZADO
// ============================================================================

class LatLngTween extends Tween<LatLng> {
  LatLngTween({LatLng? begin, LatLng? end}) : super(begin: begin, end: end);

  @override
  LatLng lerp(double t) {
    return LatLng(
      _lerpDouble(begin!.latitude, end!.latitude, t),
      _lerpDouble(begin!.longitude, end!.longitude, t),
    );
  }

  double _lerpDouble(double a, double b, double t) => a + (b - a) * t;
}
