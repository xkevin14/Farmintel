import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'home_content.dart';
import 'camera_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // Lista de pantallas para el BottomNavigationBar
  final List<Widget> _screens = [
    const HomeContent(), // Pantalla principal
    CameraScreen(), // Pantalla de la cámara
    const SettingsScreen(), // Pantalla de configuración
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode =
        Theme.of(context).brightness == Brightness.dark; // Detectar modo oscuro

    return Scaffold(
      appBar: null,
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor:
            isDarkMode ? Colors.amber : Theme.of(context).primaryColor,
        unselectedItemColor: isDarkMode ? Colors.grey[600] : Colors.grey[700],
        selectedIconTheme: IconThemeData(
          color: isDarkMode ? Colors.amber : Theme.of(context).primaryColor,
          size: 28, // Tamaño del ícono seleccionado
        ),
        unselectedIconTheme: const IconThemeData(
          size: 24, // Tamaño del ícono no seleccionado
        ),
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.home),
            label: 'home'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.pest_control),
            label: 'detect'.tr(),
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.settings),
            label: 'settings'.tr(),
          ),
        ],
        selectedLabelStyle: const TextStyle(
          fontSize: 18, // Tamaño de texto para el elemento seleccionado
          fontWeight: FontWeight.bold, // Negrita para el seleccionado
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 16, // Tamaño de texto para los elementos no seleccionados
        ),
        backgroundColor: isDarkMode
            ? Colors.black87
            : Colors.white, // Fondo adaptado al modo oscuro
      ),
    );
  }
}
