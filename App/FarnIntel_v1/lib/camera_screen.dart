import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:image_picker/image_picker.dart';
import 'api_service.dart';

class CameraScreen extends StatefulWidget {
  @override
  _CameraScreenState createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with SingleTickerProviderStateMixin {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  Offset? _focusPoint;
  late AnimationController _animationController;
  bool _showFocusAnimation = false;
  bool _showFlashAnimation = false;
  File? _capturedImage;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 500),
      vsync: this,
    );
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (_cameras!.isNotEmpty) {
        _controller =
            CameraController(_cameras![0], ResolutionPreset.ultraHigh);
        await _controller!.initialize();
        if (mounted) setState(() {});
      }
    } catch (e) {
      print("Error al inicializar la cámara: $e");
    }
  }

  Future<void> _capturePhoto() async {
    if (_controller!.value.isInitialized) {
      try {
        setState(() {
          _showFlashAnimation = true;
        });
        await Future.delayed(Duration(milliseconds: 200));
        final image = await _controller!.takePicture();
        setState(() {
          _showFlashAnimation = false;
          _capturedImage = File(image.path);
        });
        _previewImage();
      } catch (e) {
        print("Error al capturar la foto: $e");
      }
    }
  }

  void _previewImage() {
    if (_capturedImage != null) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: Image.file(_capturedImage!),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SizedBox(
                    width: 130,
                    height: 30,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        _processImage(_capturedImage!);
                      },
                      icon: Icon(Icons.check_circle, color: Colors.white),
                      label: Text("Procesar"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(67),
                        ),
                        textStyle:
                            TextStyle(fontSize: 15, fontFamily: "JosefinSans"),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 133,
                    height: 30,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        setState(() {
                          _capturedImage = null;
                        });
                      },
                      icon: Icon(Icons.cancel, color: Colors.white),
                      label: Text("Cancelar"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(67),
                        ),
                        textStyle:
                            TextStyle(fontSize: 15, fontFamily: "JosefinSans"),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
  }

  void _processImage(File image) async {
    try {
      await ApiService.processAndShowResults(context, image);
    } catch (e) {
      _showError("Error al procesar la imagen: $e");
    }
  }

  void _showError(String error) {
    if (mounted) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: Text("Error"),
          content: Text(error),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Aceptar"),
            ),
          ],
        ),
      );
    }
  }

  void _onTapFocus(TapUpDetails details) async {
    final touchX = details.localPosition.dx;
    final touchY = details.localPosition.dy;

    final focusPoint = Offset(
      touchX / MediaQuery.of(context).size.width,
      touchY / MediaQuery.of(context).size.height,
    );

    if (_controller!.value.isInitialized) {
      try {
        await _controller!.setFocusPoint(focusPoint);

        setState(() {
          _focusPoint = details.localPosition;
          _showFocusAnimation = true;
          _animationController.forward(from: 0);
        });

        Timer(Duration(milliseconds: 600), () {
          setState(() {
            _showFocusAnimation = false;
          });
        });
      } catch (e) {
        print("Error al ajustar el enfoque: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _controller == null || !_controller!.value.isInitialized
          ? Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    onTapUp: _onTapFocus,
                    child: AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: CameraPreview(_controller!),
                    ),
                  ),
                ),
                if (_showFocusAnimation && _focusPoint != null)
                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      double size =
                          40 + (20 * (1 - _animationController.value));
                      return Positioned(
                        left: _focusPoint!.dx - size / 2,
                        top: _focusPoint!.dy - size / 2,
                        child: Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.green
                                  .withOpacity(1 - _animationController.value),
                              width: 2,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                if (_showFlashAnimation)
                  Positioned.fill(
                    child: Container(
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 20),
                          child: GestureDetector(
                            onTap: () async {
                              final pickedFile = await ImagePicker()
                                  .pickImage(source: ImageSource.gallery);
                              if (pickedFile != null) {
                                _processImage(File(pickedFile.path));
                              }
                            },
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor:
                                  const Color.fromARGB(255, 36, 227, 58),
                              child: Icon(
                                Icons.photo,
                                color: Colors.white,
                                size: 35,
                              ),
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: _capturePhoto,
                          child: CircleAvatar(
                            radius: 35,
                            backgroundColor:
                                const Color.fromARGB(255, 148, 220, 33),
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 45,
                            ),
                          ),
                        ),
                        SizedBox(width: 80),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _animationController.dispose();
    super.dispose();
  }
}
