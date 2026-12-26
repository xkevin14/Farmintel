import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  // Cargar la preferencia del tema al iniciar la aplicación
  SharedPreferences prefs = await SharedPreferences.getInstance();
  bool? isDark = prefs.getBool('isDarkMode');
  ThemeMode initialTheme =
      isDark == null || !isDark ? ThemeMode.light : ThemeMode.dark;

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('es')],
      path: 'assets/lang', // Ruta donde se encuentran los JSON
      fallbackLocale: const Locale('es'),
      child: MyApp(initialTheme),
    ),
  );
}

class MyApp extends StatelessWidget {
  static final ValueNotifier<ThemeMode> themeNotifier =
      ValueNotifier(ThemeMode.light);

  final ThemeMode initialTheme;

  MyApp(this.initialTheme);

  @override
  Widget build(BuildContext context) {
    themeNotifier.value = initialTheme; // Asignar el tema inicial

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, themeMode, _) {
        return MaterialApp(
          title: '',
          theme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.light,
            fontFamily: 'JosefinSans', // Se establece la fuente en todo el tema
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.green,
            brightness: Brightness.dark,
            fontFamily:
                'JosefinSans', // Se establece la fuente en el tema oscuro
          ),
          themeMode: themeMode, // Usamos el tema seleccionado
          locale: context.locale, // Se toma la localización de EasyLocalization
          supportedLocales: context.supportedLocales,
          localizationsDelegates: context.localizationDelegates,
          debugShowCheckedModeBanner: false,
          home: const SplashScreen(),
        );
      },
    );
  }
}
