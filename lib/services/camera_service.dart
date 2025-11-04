import 'dart:io';
import 'dart:typed_data';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class CameraService {
  List<CameraDescription>? _cameras;
  CameraController? _controller;

  List<CameraDescription>? get cameras => _cameras;
  CameraController? get controller => _controller;

  Future<void> initializeCameras() async {
    try {
      _cameras = await availableCameras();
    } catch (e) {
      print('Error initializing cameras: $e');
    }
  }

  Future<CameraController?> initializeCamera({int cameraIndex = 0}) async {
    if (_cameras == null || _cameras!.isEmpty) {
      await initializeCameras();
    }

    if (_cameras == null || _cameras!.isEmpty) {
      return null;
    }

    final camera = _cameras![cameraIndex];
    _controller = CameraController(
      camera,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    return _controller;
  }

  Future<String?> takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) {
      return null;
    }

    try {
      final XFile image = await _controller!.takePicture();
      
      // Save to app directory
      final Directory appDir = await getApplicationDocumentsDirectory();
      final String dirPath = '${appDir.path}/transformation_photos';
      await Directory(dirPath).create(recursive: true);
      
      final String timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final String filePath = '$dirPath/photo_$timestamp.jpg';
      
      // Copy and optimize image
      final File sourceFile = File(image.path);
      final Uint8List imageBytes = await sourceFile.readAsBytes();
      
      // Decode and compress
      img.Image? decodedImage = img.decodeImage(imageBytes);
      if (decodedImage != null) {
        // Resize if too large (max 1920x1920)
        if (decodedImage.width > 1920 || decodedImage.height > 1920) {
          decodedImage = img.copyResize(
            decodedImage,
            width: decodedImage.width > decodedImage.height ? 1920 : null,
            height: decodedImage.height > decodedImage.width ? 1920 : null,
          );
        }
        
        // Compress and save
        final compressedBytes = img.encodeJpg(decodedImage, quality: 85);
        await File(filePath).writeAsBytes(compressedBytes);
      } else {
        // If decoding fails, just copy the original
        await sourceFile.copy(filePath);
      }
      
      return filePath;
    } catch (e) {
      print('Error taking picture: $e');
      return null;
    }
  }

  Future<void> disposeCamera() async {
    await _controller?.dispose();
    _controller = null;
  }

  void dispose() {
    disposeCamera();
  }
}

