import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'welcome_screen.dart';

class StudentHomeScreen extends StatefulWidget {
  const StudentHomeScreen({super.key});

  @override
  State<StudentHomeScreen> createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _currentIndex = 0;
  final PageController _pageController = PageController();

  // Datos del usuario
  String _userName = '';
  String _userCareer = '';
  String _userSemester = '';
  List<String> _favoriteLocations = [];
  List<Map<String, dynamic>> _recentRoutes = [];
  bool _notificationsEnabled = true;
  bool _darkModeEnabled = false;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOut));

    _fadeController.forward();
    _slideController.forward();
    _loadUserData();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _loadUserData() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      setState(() {
        _userName = user.displayName ?? 'Estudiante TECSUP';
        _userCareer = 'Ingeniería de Software'; // Simulado
        _userSemester = 'VI Semestre'; // Simulado
        _favoriteLocations = ['Biblioteca', 'Laboratorio 301', 'Cafetería'];
        _recentRoutes = [
          {'from': 'Entrada Principal', 'to': 'Biblioteca', 'time': '08:30'},
          {'from': 'Biblioteca', 'to': 'Lab 301', 'time': '10:15'},
          {'from': 'Lab 301', 'to': 'Cafetería', 'time': '12:00'},
        ];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1565C0), Color(0xFF0D47A1), Color(0xFF0A2472)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() => _currentIndex = index);
                      },
                      children: [
                        _buildHomeView(),
                        _buildMapView(),
                        _buildRoutesView(),
                        _buildProfileView(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildAppBar() {
    final user = FirebaseAuth.instance.currentUser;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.white.withOpacity(0.2),
            child: Text(
              _userName.isNotEmpty ? _userName[0].toUpperCase() : 'E',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _userName.isNotEmpty ? _userName : 'Estudiante',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  user?.email ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showNotifications(),
            icon: Stack(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.notifications,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Positioned(
                  right: 6,
                  top: 6,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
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

  Widget _buildHomeView() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bienvenida personalizada
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.waving_hand,
                        color: Color(0xFF1565C0),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '¡Bienvenido de vuelta!',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          Text(
                            _userCareer,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1565C0),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Text(
                        _userSemester,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  'Tu día en TECSUP',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildQuickStat('Clases Hoy', '4', Icons.school),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickStat(
                        'Próxima Clase',
                        '10:30',
                        Icons.schedule,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildQuickStat(
                        'Lab Reservado',
                        'A-301',
                        Icons.science,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Accesos rápidos
          Text(
            'Accesos Rápidos',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          Flexible(
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.0, // ajusta la altura de las cards
              children: [
                _buildQuickAccessCard(
                  icon: Icons.navigation,
                  title: 'Navegar a\nClase',
                  subtitle: 'Próxima: Lab A-301',
                  color: Colors.green,
                  onTap: () => _navigateToClass(),
                ),
                _buildQuickAccessCard(
                  icon: Icons.bookmark,
                  title: 'Lugares\nFavoritos',
                  subtitle: '${_favoriteLocations.length} guardados',
                  color: Colors.orange,
                  onTap: () => _showFavoriteLocations(),
                ),
                _buildQuickAccessCard(
                  icon: Icons.schedule,
                  title: 'Mi Horario',
                  subtitle: 'Ver cronograma',
                  color: Colors.purple,
                  onTap: () => _showSchedule(),
                ),
                _buildQuickAccessCard(
                  icon: Icons.group,
                  title: 'Compañeros\nCerca',
                  subtitle: '8 estudiantes',
                  color: Colors.teal,
                  onTap: () => _showNearbyStudents(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccessCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMapView() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header del mapa estudiantil
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.map,
                    color: Color(0xFF1565C0),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mapa Inteligente',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                      Text(
                        'Navegación personalizada',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _showMapSettings(),
                  icon: const Icon(Icons.settings, color: Colors.grey),
                ),
              ],
            ),
          ),

          // Mapa con funcionalidades avanzadas
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  // Fondo del mapa
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(20),
                        bottomRight: Radius.circular(20),
                      ),
                    ),
                    child: CustomPaint(painter: StudentCampusMapPainter()),
                  ),

                  // Ubicaciones con estado para estudiantes
                  _buildStudentLocationPin(
                    'Biblioteca',
                    0.4,
                    0.3,
                    isOpen: true,
                    isBusy: false,
                  ),
                  _buildStudentLocationPin(
                    'Lab A-301',
                    0.7,
                    0.4,
                    isOpen: true,
                    isBusy: true,
                  ),
                  _buildStudentLocationPin(
                    'Cafetería',
                    0.6,
                    0.7,
                    isOpen: true,
                    isBusy: false,
                  ),
                  _buildStudentLocationPin(
                    'Aula 205',
                    0.3,
                    0.5,
                    isOpen: false,
                    isBusy: false,
                  ),

                  // Compañeros cerca
                  _buildStudentPin('Ana M.', 0.5, 0.35),
                  _buildStudentPin('Carlos R.', 0.65, 0.45),
                  _buildStudentPin('María L.', 0.55, 0.65),

                  // Tu ubicación
                  Positioned(
                    left: MediaQuery.of(context).size.width * 0.5 - 32,
                    top: MediaQuery.of(context).size.height * 0.4 - 32,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue[600],
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.blue.withOpacity(0.4),
                            blurRadius: 15,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.person_pin_circle,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),

                  // Ruta activa
                  if (_recentRoutes.isNotEmpty) _buildActiveRoute(),
                ],
              ),
            ),
          ),

          // Controles avanzados del mapa
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildAdvancedMapControl(
                  icon: Icons.navigation,
                  label: 'Ruta a Clase',
                  onPressed: () => _startNavigation(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAdvancedMapControl(
                  icon: Icons.people,
                  label: 'Ver Compañeros',
                  onPressed: () => _toggleStudentsView(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAdvancedMapControl(
                  icon: Icons.bookmark_add,
                  label: 'Guardar Lugar',
                  onPressed: () => _saveCurrentLocation(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildAdvancedMapControl(
                  icon: Icons.share_location,
                  label: 'Compartir',
                  onPressed: () => _shareLocation(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStudentLocationPin(
    String name,
    double leftRatio,
    double topRatio, {
    required bool isOpen,
    required bool isBusy,
  }) {
    Color pinColor = isOpen
        ? (isBusy ? Colors.orange : Colors.green)
        : Colors.red;

    return Positioned(
      left: MediaQuery.of(context).size.width * leftRatio - 16,
      top: MediaQuery.of(context).size.height * topRatio - 16,
      child: GestureDetector(
        onTap: () => _showLocationInfo(name, isOpen, isBusy),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: pinColor,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(
                Icons.location_on,
                color: Colors.white,
                size: 16,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Text(
                name,
                style: const TextStyle(
                  fontSize: 8,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentPin(
    String studentName,
    double leftRatio,
    double topRatio,
  ) {
    return Positioned(
      left: MediaQuery.of(context).size.width * leftRatio - 16,
      top: MediaQuery.of(context).size.height * topRatio - 16,
      child: GestureDetector(
        onTap: () => _showStudentInfo(studentName),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.purple,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person, color: Colors.white, size: 12),
            ),
            Text(
              studentName,
              style: const TextStyle(
                fontSize: 8,
                fontWeight: FontWeight.w600,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveRoute() {
    return CustomPaint(size: Size.infinite, painter: RoutePainter());
  }

  Widget _buildAdvancedMapControl({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: const Color(0xFF1565C0),
          padding: const EdgeInsets.symmetric(vertical: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutesView() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1565C0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.route,
                    color: Color(0xFF1565C0),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mis Rutas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                      Text(
                        'Rutas personalizadas y recientes',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _createNewRoute(),
                  icon: const Icon(Icons.add, size: 16),
                  label: const Text('Nueva'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1565C0),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Rutas recientes
          Text(
            'Rutas Recientes',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              itemCount: _recentRoutes.length,
              itemBuilder: (context, index) {
                final route = _recentRoutes[index];
                return _buildRouteCard(
                  from: route['from'],
                  to: route['to'],
                  time: route['time'],
                  onTap: () => _selectRoute(route),
                );
              },
            ),
          ),

          const SizedBox(height: 20),

          // Rutas favoritas
          Text(
            'Lugares Favoritos',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 12),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _favoriteLocations
                .map((location) => _buildFavoriteChip(location))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteCard({
    required String from,
    required String to,
    required String time,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.directions,
                  color: Colors.blue[600],
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$from → $to',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Última vez: $time',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFavoriteChip(String location) {
    return GestureDetector(
      onTap: () => _navigateToFavorite(location),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark, color: Colors.orange[600], size: 16),
            const SizedBox(width: 8),
            Text(
              location,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1565C0),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileView() {
    final user = FirebaseAuth.instance.currentUser;

    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header del perfil
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: const Color(0xFF1565C0).withOpacity(0.1),
                  child: Text(
                    _userName.isNotEmpty ? _userName[0].toUpperCase() : 'E',
                    style: const TextStyle(
                      color: Color(0xFF1565C0),
                      fontWeight: FontWeight.bold,
                      fontSize: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _userName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1565C0),
                        ),
                      ),
                      Text(
                        user?.email ?? '',
                        style: TextStyle(color: Colors.grey[600], fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          _userCareer,
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _editProfile(),
                  icon: const Icon(Icons.edit, color: Colors.grey),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Estadísticas del estudiante
          Row(
            children: [
              Expanded(
                child: _buildStatCard('Rutas\nUsadas', '23', Icons.route),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  'Lugares\nGuardados',
                  '${_favoriteLocations.length}',
                  Icons.bookmark,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard('Tiempo\nAhorrado', '2.5h', Icons.timer),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Configuración y opciones
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _buildProfileSection(
                    title: 'Configuración de Navegación',
                    children: [
                      _buildSettingTile(
                        icon: Icons.notifications,
                        title: 'Notificaciones de Ruta',
                        subtitle: 'Recibe alertas sobre tus rutas',
                        trailing: Switch(
                          value: _notificationsEnabled,
                          onChanged: (value) =>
                              setState(() => _notificationsEnabled = value),
                          activeColor: const Color(0xFF1565C0),
                        ),
                      ),
                      _buildSettingTile(
                        icon: Icons.dark_mode,
                        title: 'Modo Oscuro',
                        subtitle: 'Cambia la apariencia de la app',
                        trailing: Switch(
                          value: _darkModeEnabled,
                          onChanged: (value) =>
                              setState(() => _darkModeEnabled = value),
                          activeColor: const Color(0xFF1565C0),
                        ),
                      ),
                      _buildSettingTile(
                        icon: Icons.language,
                        title: 'Idioma',
                        subtitle: 'Español',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _changeLanguage(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _buildProfileSection(
                    title: 'Privacidad y Seguridad',
                    children: [
                      _buildSettingTile(
                        icon: Icons.visibility,
                        title: 'Visibilidad de Ubicación',
                        subtitle: 'Controla quién puede verte en el mapa',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _privacySettings(),
                      ),
                      _buildSettingTile(
                        icon: Icons.lock,
                        title: 'Cambiar Contraseña',
                        subtitle: 'Actualiza tu contraseña',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _changePassword(),
                      ),
                      _buildSettingTile(
                        icon: Icons.delete,
                        title: 'Limpiar Datos de Rutas',
                        subtitle: 'Elimina el historial de navegación',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _clearRouteData(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  _buildProfileSection(
                    title: 'Soporte',
                    children: [
                      _buildSettingTile(
                        icon: Icons.help,
                        title: 'Centro de Ayuda',
                        subtitle: 'Preguntas frecuentes y tutoriales',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showHelp(),
                      ),
                      _buildSettingTile(
                        icon: Icons.feedback,
                        title: 'Enviar Comentarios',
                        subtitle: 'Comparte tu experiencia',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _sendFeedback(),
                      ),
                      _buildSettingTile(
                        icon: Icons.info,
                        title: 'Acerca de',
                        subtitle: 'Versión 1.0.0',
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => _showAbout(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // Botón de cerrar sesión
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.red.withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton.icon(
                      onPressed: () => _showLogoutDialog(),
                      icon: const Icon(Icons.logout),
                      label: const Text('Cerrar Sesión'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red[500],
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1565C0),
            ),
          ),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1565C0),
              ),
            ),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF1565C0).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: const Color(0xFF1565C0), size: 20),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(
        subtitle,
        style: TextStyle(color: Colors.grey[600], fontSize: 12),
      ),
      trailing: trailing,
      onTap: onTap,
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        },
        selectedItemColor: const Color(0xFF1565C0),
        unselectedItemColor: Colors.grey[400],
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        backgroundColor: Colors.white,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
          BottomNavigationBarItem(icon: Icon(Icons.map), label: 'Mapa'),
          BottomNavigationBarItem(icon: Icon(Icons.route), label: 'Rutas'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }

  // Métodos de funcionalidad
  void _navigateToClass() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🎯 Navegando al Laboratorio A-301...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showFavoriteLocations() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Lugares Favoritos'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _favoriteLocations
              .map(
                (location) => ListTile(
                  leading: const Icon(Icons.bookmark, color: Colors.orange),
                  title: Text(location),
                  trailing: IconButton(
                    icon: const Icon(Icons.navigation),
                    onPressed: () {
                      Navigator.pop(context);
                      _navigateToFavorite(location);
                    },
                  ),
                ),
              )
              .toList(),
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

  void _showSchedule() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Mi Horario'),
        content: const Text(
          'Próxima implementación: Integración con el sistema académico',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _showNearbyStudents() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('👥 Mostrando 8 compañeros cerca de ti'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Notificaciones'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            ListTile(
              leading: Icon(Icons.schedule, color: Colors.blue),
              title: Text('Próxima clase en 15 min'),
              subtitle: Text('Lab A-301 - Programación'),
            ),
            ListTile(
              leading: Icon(Icons.people, color: Colors.green),
              title: Text('Ana está cerca de ti'),
              subtitle: Text('En la biblioteca'),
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

  void _showMapSettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('⚙️ Configuraciones del mapa próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showLocationInfo(String name, bool isOpen, bool isBusy) {
    String status = isOpen ? (isBusy ? 'Ocupado' : 'Disponible') : 'Cerrado';
    Color statusColor = isOpen
        ? (isBusy ? Colors.orange : Colors.green)
        : Colors.red;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Estado: $status',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Información detallada sobre $name'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _navigateToLocation(name);
            },
            child: const Text('Navegar'),
          ),
        ],
      ),
    );
  }

  void _showStudentInfo(String studentName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(studentName),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Compañero de clase'),
            SizedBox(height: 8),
            Text('Última vez visto: Hace 5 minutos'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _sendMessage(studentName);
            },
            child: const Text('Enviar mensaje'),
          ),
        ],
      ),
    );
  }

  void _startNavigation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🧭 Iniciando navegación a tu próxima clase...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _toggleStudentsView() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('👥 Alternando vista de compañeros'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _saveCurrentLocation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar Ubicación'),
        content: const TextField(
          decoration: InputDecoration(
            labelText: 'Nombre del lugar',
            hintText: 'Ej: Mi lugar favorito',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('📍 Ubicación guardada en favoritos'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _shareLocation() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📤 Compartiendo tu ubicación...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _createNewRoute() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🗺️ Creador de rutas próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _selectRoute(Map<String, dynamic> route) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '🚶‍♂️ Ruta seleccionada: ${route['from']} → ${route['to']}',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToFavorite(String location) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🎯 Navegando a $location...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _navigateToLocation(String location) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('🧭 Navegando a $location...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _sendMessage(String studentName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('💬 Enviando mensaje a $studentName...'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _editProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✏️ Editor de perfil próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changeLanguage() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🌐 Cambio de idioma próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _privacySettings() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔒 Configuración de privacidad próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _changePassword() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🔑 Cambio de contraseña próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _clearRouteData() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limpiar Datos'),
        content: const Text(
          '¿Estás seguro de que quieres eliminar todo el historial de rutas?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('🗑️ Datos de rutas eliminados'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Eliminar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showHelp() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('❓ Centro de ayuda próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _sendFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('💬 Sistema de feedback próximamente'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showAbout() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Acerca de Tecxion WAA'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sistema de Geolocalización Institucional'),
            SizedBox(height: 8),
            Text('Versión: 1.0.0'),
            Text('Desarrollado para TECSUP'),
            SizedBox(height: 16),
            Text('© 2024 Tecxion WAA Team'),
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

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await FirebaseAuth.instance.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text(
              'Cerrar Sesión',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

// Painter personalizado para el mapa del estudiante
class StudentCampusMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Dibujar edificios con más detalles
    paint.color = Colors.grey[300]!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.1,
          size.height * 0.2,
          size.width * 0.25,
          size.height * 0.3,
        ),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.4,
          size.height * 0.1,
          size.width * 0.3,
          size.height * 0.25,
        ),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.65,
          size.height * 0.35,
          size.width * 0.25,
          size.height * 0.2,
        ),
        const Radius.circular(8),
      ),
      paint,
    );

    // Dibujar caminos principales
    paint.color = Colors.grey[400]!;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, size.height * 0.45, size.width, size.height * 0.08),
        const Radius.circular(4),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.35, 0, size.width * 0.08, size.height),
        const Radius.circular(4),
      ),
      paint,
    );

    // Áreas verdes más definidas
    paint.color = Colors.green[200]!;
    canvas.drawCircle(
      Offset(size.width * 0.2, size.height * 0.7),
      size.width * 0.08,
      paint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.8, size.height * 0.2),
      size.width * 0.06,
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Painter para rutas activas
class RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue[600]!
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    final path = Path();

    // Dibujar ruta desde la ubicación actual hasta el destino
    path.moveTo(size.width * 0.5, size.height * 0.4);
    path.quadraticBezierTo(
      size.width * 0.6,
      size.height * 0.2,
      size.width * 0.7,
      size.height * 0.4,
    );

    // Efecto de línea discontinua
    final dashPaint = Paint()
      ..color = Colors.blue[600]!
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, dashPaint);

    // Dibujar puntos de ruta
    paint.style = PaintingStyle.fill;
    canvas.drawCircle(Offset(size.width * 0.5, size.height * 0.4), 6, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.4), 6, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
