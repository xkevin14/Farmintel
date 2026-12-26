import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:lucide_icons/lucide_icons.dart';

class ApiService {
  static const String apiUrl =
      "https://farmintelapi.pythonanywhere.com/predict";

  static Future<void> processAndShowResults(
      BuildContext context, File image) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 18, 136, 81),
                Color.fromARGB(255, 71, 183, 58)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 15,
                offset: Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              CircularProgressIndicator(
                  color: Color.fromARGB(255, 17, 38, 198)),
              SizedBox(height: 16),
              Text(
                "Procesando...",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 12, 40, 153),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    try {
      final response = await _sendToAPI(image);
      Navigator.pop(context);

      if (response != null) {
        final imageData = base64Decode(response['image_base64']);
        final classNames = response['class_names'];
        final details = response['details'];
        final damagePercentages = response['damage_percentages'];

        _showResultsDialog(
            context, imageData, classNames, details, damagePercentages);
      } else {
        _showErrorDialog(
            context, "No se obtuvo una respuesta válida del servidor.");
      }
    } catch (e) {
      Navigator.pop(context);
      _showErrorDialog(context, "Error: $e");
    }
  }

  static Future<Map<String, dynamic>?> _sendToAPI(File image) async {
    try {
      final request = http.MultipartRequest('POST', Uri.parse(apiUrl));
      request.files.add(await http.MultipartFile.fromPath('file', image.path));

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.bytesToString();
        return jsonDecode(responseData);
      } else {
        throw Exception("Error de conexión: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error de conexión de red: $e");
    }
  }

  static void _showResultsDialog(BuildContext context, Uint8List imageData,
      dynamic classNames, dynamic details, dynamic damagePercentages) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Row(
          children: const [
            Icon(LucideIcons.checkCircle, color: Colors.green),
            SizedBox(width: 10),
            Text("Resultados"),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.memory(
                  imageData,
                  width: MediaQuery.of(context).size.width * 0.9,
                  height: MediaQuery.of(context).size.height * 0.5,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 20),
              if (classNames is List &&
                  details is List &&
                  damagePercentages is List)
                ...List.generate(classNames.length, (index) {
                  return Column(
                    children: [
                      ListTile(
                        leading: const Icon(LucideIcons.info,
                            color: Color.fromARGB(255, 33, 200, 58)),
                        title: Text(
                          "Clase: ${classNames[index]}",
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(details[index],
                            style: const TextStyle(fontSize: 18)),
                      ),
                      // Asegúrate de que esta parte esté bien configurada
                      if (classNames[index] == "Con_daño" &&
                          index < damagePercentages.length)
                        Text(
                          "Porcentaje de daño: ${damagePercentages[index].toStringAsFixed(2)}%",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.red, // Letras rojas
                          ),
                        ),
                    ],
                  );
                }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Aceptar"),
          ),
        ],
      ),
    );
  }

  static void _showErrorDialog(BuildContext context, String error) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: Row(
          children: const [
            Icon(LucideIcons.alertCircle, color: Colors.red),
            SizedBox(width: 10),
            Text("Error"),
          ],
        ),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Aceptar"),
          ),
        ],
      ),
    );
  }
}

class ImageDetectionApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.green),
      ),
      home: ImageDetectionScreen(),
    );
  }
}

class ImageDetectionScreen extends StatefulWidget {
  @override
  _ImageDetectionScreenState createState() => _ImageDetectionScreenState();
}

class _ImageDetectionScreenState extends State<ImageDetectionScreen> {
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Detección Inteligente")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Image.file(_selectedImage!, height: 300, width: 300),
                  )
                : const Icon(LucideIcons.image, size: 100, color: Colors.grey),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(LucideIcons.image),
              label: const Text("Seleccionar Imagen"),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _selectedImage != null
                  ? () =>
                      ApiService.processAndShowResults(context, _selectedImage!)
                  : null,
              icon: const Icon(LucideIcons.uploadCloud),
              label: const Text("Enviar a la API"),
            ),
          ],
        ),
      ),
    );
  }
}

void main() => runApp(ImageDetectionApp());
