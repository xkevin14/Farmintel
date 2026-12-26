import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = MyApp.themeNotifier.value == ThemeMode.dark;

  @override
  void initState() {
    super.initState();
    _loadTheme(); // Cargar la preferencia de tema cuando la pantalla se inicializa
  }

  // Cargar el tema guardado desde SharedPreferences
  Future<void> _loadTheme() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    bool? isDark = prefs.getBool('isDarkMode');
    if (isDark != null) {
      setState(() {
        _isDarkMode = isDark;
        MyApp.themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
      });
    }
  }

  // Guardar el tema seleccionado en SharedPreferences
  void _toggleDarkMode(bool value) async {
    setState(() {
      _isDarkMode = value;
      MyApp.themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
    });

    // Guardar la preferencia del tema
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', value);
  }

  void _changeLanguage(String? languageCode) {
    if (languageCode != null) {
      setState(() {
        context.setLocale(Locale(languageCode));
      });
    }
  }

  void _shareApp() {
    const String appUrl =
        "https://mega.nz/folder/bkRmHSRQ#2p2fF7qv3hqJRBMFKOxM5g";
    Share.share('${'share_with_friends'.tr()} $appUrl');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        padding: const EdgeInsets.all(20.0),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _isDarkMode
                ? [Colors.black87, Colors.black54]
                : [Colors.white, Colors.grey[200]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 40), // Espacio superior
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: _isDarkMode
                          ? [Colors.amber, Colors.deepOrange]
                          : [Colors.blueAccent, Colors.lightBlue],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _isDarkMode
                            ? Colors.amber.withOpacity(0.5)
                            : Colors.blueAccent.withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.settings,
                  size: 64,
                  color: _isDarkMode ? Colors.black : Colors.white,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildSettingOption(
                    icon: Icons.dark_mode,
                    iconColor: Colors.amberAccent,
                    title: 'dark_mode'.tr(),
                    trailing: Switch(
                      value: _isDarkMode,
                      onChanged: _toggleDarkMode,
                      activeColor: Colors.amberAccent,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSettingOption(
                    icon: Icons.language,
                    iconColor: Colors.blueAccent,
                    title: 'language'.tr(),
                    trailing: DropdownButton<String>(
                      value: context.locale.languageCode,
                      underline: Container(),
                      onChanged: _changeLanguage,
                      items: const [
                        DropdownMenuItem(value: 'es', child: Text('Español')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildSettingOption(
                    icon: Icons.share,
                    iconColor: Colors.greenAccent,
                    title: 'share_with_friends'.tr(),
                    onTap: _shareApp,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingOption({
    required IconData icon,
    required Color iconColor,
    required String title,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        color: _isDarkMode ? Colors.grey[850] : Colors.white,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 20.0),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: iconColor.withOpacity(0.2),
                radius: 25,
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    color: _isDarkMode ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (trailing != null) trailing,
            ],
          ),
        ),
      ),
    );
  }
}
