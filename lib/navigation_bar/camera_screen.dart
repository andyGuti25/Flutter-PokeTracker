import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  CameraController? _controller; // Controller for managing the camera
  List<CameraDescription>? _cameras; // List of available cameras
  bool _loading = true; // Loading state for initialization
  XFile? _capturedImage; // Stores the captured image

  @override
  void initState() {
    super.initState();
    _initCamera(); // Initialize the camera when the screen loads
  }

  Future<void> _initCamera() async {
    // Request camera permission first
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      setState(() {
        _loading = false;
      });
      return;
    }

    // Get available cameras
    _cameras = await availableCameras();
    if (_cameras!.isNotEmpty) {
      // Initialize the first available camera
      _controller = CameraController(_cameras![0], ResolutionPreset.medium);
      await _controller!.initialize();
    }

    setState(() {
      _loading = false;
    });
  }

  // Capture a picture
  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    final image = await _controller!.takePicture();
    setState(() {
      _capturedImage = image;
    });
  }

  @override
  void dispose() {
    _controller?.dispose(); // Dispose camera resources when leaving the screen
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const Center(child: Text("No se pudo acceder a la cámara"));
    }

    return Scaffold(
      body: Column(
        children: [
          // Camera live preview
          Expanded(child: CameraPreview(_controller!)),

          // Show captured image preview if available
          if (_capturedImage != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Image.file(File(_capturedImage!.path), height: 150),
            ),

          // Capture button
          Center(
            child: ElevatedButton.icon(
              onPressed: _takePicture,
              icon: const Icon(Icons.camera),
              label: const Text("Tomar Foto"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
