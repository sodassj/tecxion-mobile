import 'package:flutter/material.dart';
import 'welcome_screen.dart';
import 'package:tecxion_flutter/widgets/campus_map.dart';

class VisitorHomeScreen extends StatefulWidget {
  const VisitorHomeScreen({super.key});

  @override
  State<VisitorHomeScreen> createState() => _VisitorHomeScreenState();
}

class _VisitorHomeScreenState extends State<VisitorHomeScreen>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  int _currentIndex = 0;
  final PageController _pageController = PageController();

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
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _pageController.dispose();
    super.dispose();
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
                        const CampusMapWidget(), // Aquí tu mapa interactivo
                        _buildServicesView(),
                        _buildInfoView(),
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Image.asset(
              'assets/images/tecxion-logo3.png',
              width: 65,
              height: 65,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  'assets/images/logo-tec1.png',
                  width: 100,
                  height: 30,
                  fit: BoxFit.contain,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.visibility,
                      color: Colors.white.withOpacity(0.9),
                      size: 12,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Modo Visitante',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _showExitDialog(),
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.exit_to_app,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesView() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header animado con gradiente
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (context, double value, child) {
              return Transform.scale(
                scale: 0.8 + (0.2 * value),
                child: Opacity(
                  opacity: value.clamp(0.0, 1.0).toDouble(),
                  child: child,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.room_service_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Servicios del Campus',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Todo lo que necesitas saber',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Grid de servicios con animación escalonada
          Expanded(
            child: GridView.builder(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.0,
              ),
              itemCount: 6,
              itemBuilder: (context, index) {
                return _buildEnhancedServiceCard(
                  _getServiceData(index, context),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getServiceData(int index, BuildContext context) {
    final services = [
      {
        'icon': Icons.info_outline_rounded,
        'title': 'Información\nGeneral',
        'subtitle': 'Horarios y contacto',
        'color': const Color(0xFF2196F3),
        'gradient': [const Color(0xFF2196F3), const Color(0xFF1976D2)],
        'onTap': () => _showGeneralInfo(context),
      },
      {
        'icon': Icons.local_parking_rounded,
        'title': 'Estacionamiento',
        'subtitle': 'Zonas disponibles',
        'color': const Color(0xFF4CAF50),
        'gradient': [const Color(0xFF4CAF50), const Color(0xFF388E3C)],
        'onTap': () => _showParkingInfo(context),
      },
      {
        'icon': Icons.restaurant_rounded,
        'title': 'Cafetería',
        'subtitle': 'Horarios de servicio',
        'color': const Color(0xFFFF9800),
        'gradient': [const Color(0xFFFF9800), const Color(0xFFF57C00)],
        'onTap': () => _showCafeteriaInfo(context),
      },
      {
        'icon': Icons.wifi_rounded,
        'title': 'Wi-Fi Visitante',
        'subtitle': 'Red: TECSUP_Guest',
        'color': const Color(0xFF9C27B0),
        'gradient': [const Color(0xFF9C27B0), const Color(0xFF7B1FA2)],
        'onTap': () => _showWifiInfo(context),
      },
      {
        'icon': Icons.security_rounded,
        'title': 'Seguridad',
        'subtitle': 'Contacto emergencia',
        'color': const Color(0xFFF44336),
        'gradient': [const Color(0xFFF44336), const Color(0xFFD32F2F)],
        'onTap': () => _showSecurityInfo(context),
      },
      {
        'icon': Icons.directions_bus_rounded,
        'title': 'Transporte',
        'subtitle': 'Rutas y horarios',
        'color': const Color(0xFF009688),
        'gradient': [const Color(0xFF009688), const Color(0xFF00796B)],
        'onTap': () => _showTransportInfo(context),
      },
    ];
    return services[index];
  }

  Widget _buildEnhancedServiceCard(Map<String, dynamic> data) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(
        20,
      ), // Mantiene los bordes redondeados
      child: Material(
        color: Colors.white, // Color del contenedor
        elevation: 5, // Sombra si quieres
        shadowColor: (data['color'] as Color).withOpacity(0.2),
        child: InkWell(
          onTap: data['onTap'],
          borderRadius: BorderRadius.circular(20), // Bordes del ripple
          child: Container(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icono con gradiente
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: data['gradient'] as List<Color>,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    data['icon'] as IconData,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  data['title'] as String,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0D47A1),
                    fontFamily: 'NotoSans',
                    fontFamilyFallback: ['NotoColorEmoji'],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  data['subtitle'] as String,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontFamily: 'NotoSans',
                    fontFamilyFallback: ['NotoColorEmoji'],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  // ============================================================================
  // INFORMACIÓN - VERSION MEJORADA
  // ============================================================================

  Widget _buildInfoView() {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header animado compacto
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 600),
            builder: (context, double value, child) {
              return Transform.scale(
                scale: 0.8 + (0.2 * value),
                child: Opacity(
                  opacity: value.clamp(0.0, 1.0).toDouble(),
                  child: child,
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16), // antes 24
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1565C0), Color(0xFF0D47A1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16), // antes 24
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1565C0).withOpacity(0.4),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10), // antes 14
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12), // antes 16
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: const Icon(
                      Icons.school_rounded,
                      color: Colors.white,
                      size: 24, // antes 32
                    ),
                  ),
                  const SizedBox(width: 12), // antes 20
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sobre TECSUP',
                          style: TextStyle(
                            fontSize: 18, // antes 22
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: -0.5,
                          ),
                        ),
                        SizedBox(height: 2), // antes 4
                        Text(
                          'Información institucional',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12, // antes 14
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16), // antes 20
          // Lista de información con animación
          Expanded(
            child: ListView.builder(
              itemCount: 4,
              padding: const EdgeInsets.only(bottom: 16),
              itemBuilder: (context, index) {
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: 1.0),
                  duration: Duration(milliseconds: 400 + (index * 100)),
                  curve: Curves.easeOutBack,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(30 * (1 - value), 0),
                      child: Opacity(
                        opacity: value.clamp(0.0, 1.0).toDouble(),
                        child: child,
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _buildEnhancedInfoCard(_getInfoData(index)),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getInfoData(int index) {
    final infoItems = [
      {
        'icon': Icons.access_time_rounded,
        'title': 'Horarios de Atención',
        'content':
            '🕐 Lunes a Viernes: 7:00 AM - 9:00 PM\n🕐 Sábados: 8:00 AM - 6:00 PM\n🚫 Domingos: Cerrado',
        'color': const Color(0xFF2196F3),
        'gradient': [const Color(0xFF2196F3), const Color(0xFF1976D2)],
      },
      {
        'icon': Icons.phone_rounded,
        'title': 'Contacto',
        'content':
            '📞 Mesa de Partes: (01) 317-3900\n🚨 Emergencias: Ext. 911\n📧 Informes: informes@tecsup.edu.pe',
        'color': const Color(0xFF4CAF50),
        'gradient': [const Color(0xFF4CAF50), const Color(0xFF388E3C)],
      },
      {
        'icon': Icons.location_city_rounded,
        'title': 'Ubicación',
        'content':
            '📍 Av. Cascanueces Sur 2231\n🏙️ Santa Anita, Lima 43\n🇵🇪 PERÚ',
        'color': const Color(0xFFFF9800),
        'gradient': [const Color(0xFFFF9800), const Color(0xFFF57C00)],
      },
      {
        'icon': Icons.rule_rounded,
        'title': 'Normas para Visitantes',
        'content':
            '✓ Registrarse en recepción\n✓ Portar identificación visible\n✓ Respetar áreas restringidas\n✓ Seguir indicaciones del personal',
        'color': const Color(0xFFF44336),
        'gradient': [const Color(0xFFF44336), const Color(0xFFD32F2F)],
      },
    ];
    return infoItems[index];
  }

  Widget _buildEnhancedInfoCard(Map<String, dynamic> data) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: (data['color'] as Color).withOpacity(0.15),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con gradiente
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: data['gradient'] as List<Color>,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: Icon(
                    data['icon'] as IconData,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    data['title'] as String,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: -0.3,
                      fontFamily: 'NotoSans',
                      fontFamilyFallback: ['NotoColorEmoji'],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Contenido
          Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: (data['color'] as Color).withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: Text(
                data['content'] as String,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                  height: 1.8,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'NotoSans',
                  fontFamilyFallback: ['NotoColorEmoji'],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================================
  // DIÁLOGOS MEJORADOS
  // ============================================================================

  void _showGeneralInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Información General',
      '🎓 TECSUP es una institución de educación superior tecnológica reconocida por su excelencia académica y vinculación con la industria.\n\n✨ Formamos profesionales de alto nivel en tecnología e ingeniería.',
      Icons.info_outline_rounded,
      const Color(0xFF2196F3),
      [const Color(0xFF2196F3), const Color(0xFF1976D2)],
    );
  }

  void _showParkingInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Estacionamiento',
      '🅿️ Zona A: Visitantes (Gratuito 2 horas)\n🅿️ Zona B: Personal\n🅿️ Zona C: Estudiantes\n\n🕐 Horario: 6:00 AM - 10:00 PM',
      Icons.local_parking_rounded,
      const Color(0xFF4CAF50),
      [const Color(0xFF4CAF50), const Color(0xFF388E3C)],
    );
  }

  void _showCafeteriaInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Cafetería',
      '☕ Horarios:\n\n🌅 Desayuno: 7:00 AM - 9:30 AM\n🍽️ Almuerzo: 12:00 PM - 3:00 PM\n🍪 Merienda: 3:30 PM - 6:00 PM\n\n💳 Aceptamos efectivo y tarjetas.',
      Icons.restaurant_rounded,
      const Color(0xFFFF9800),
      [const Color(0xFFFF9800), const Color(0xFFF57C00)],
    );
  }

  void _showWifiInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Wi-Fi Visitante',
      '📶 Red: TECSUP_Guest\n🔐 Contraseña: visitante2024\n\n⚡ Velocidad limitada para navegación básica\n⏱️ Duración: 4 horas máximo',
      Icons.wifi_rounded,
      const Color(0xFF9C27B0),
      [const Color(0xFF9C27B0), const Color(0xFF7B1FA2)],
    );
  }

  void _showSecurityInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Seguridad',
      '🛡️ Central de Seguridad: Ext. 911\n🚑 Emergencias Médicas: Ext. 912\n📍 Ubicación: Edificio Principal, 1er piso\n\n⏰ Disponible 24/7',
      Icons.security_rounded,
      const Color(0xFFF44336),
      [const Color(0xFFF44336), const Color(0xFFD32F2F)],
    );
  }

  void _showTransportInfo(BuildContext context) {
    _showEnhancedDialog(
      context,
      'Transporte',
      '🚌 Líneas de Bus:\n• Línea 301: Av. Nicolás Ayllón\n• Línea 404: Carretera Central\n\n🚇 Metropolitano:\n• Estación Hermilio Valdizán\n  (15 min caminando)',
      Icons.directions_bus_rounded,
      const Color(0xFF009688),
      [const Color(0xFF009688), const Color(0xFF00796B)],
    );
  }

  void _showEnhancedDialog(
    BuildContext context,
    String title,
    String content,
    IconData icon,
    Color color,
    List<Color> gradient,
  ) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 30,
                offset: const Offset(0, 15),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header con gradiente
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradient,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.3),
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 40),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ],
                ),
              ),

              // Contenido
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: color.withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        content,
                        textAlign: TextAlign.left,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.grey[800],
                          height: 1.7,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: color,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                          shadowColor: color.withOpacity(0.5),
                        ),
                        child: const Text(
                          'Entendido',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Salir del Modo Visitante'),
        content: const Text(
          '¿Deseas volver a la pantalla principal para registrarte o iniciar sesión?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const WelcomeScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1565C0),
            ),
            child: const Text(
              'Continuar',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  // 👇 Pega aquí el nuevo método
  Widget _buildBottomNavigationBar() {
    return BottomNavigationBar(
      currentIndex: _currentIndex,
      backgroundColor: const Color(0xFF0D47A1),
      selectedItemColor: Colors.white,
      unselectedItemColor: Colors.white70,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        setState(() => _currentIndex = index);
        _pageController.jumpToPage(index);
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.map_rounded), label: 'Mapa'),
        BottomNavigationBarItem(
          icon: Icon(Icons.room_service_rounded),
          label: 'Servicios',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.info_outline_rounded),
          label: 'Información',
        ),
      ],
    );
  }
}
