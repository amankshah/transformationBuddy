import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:camera/camera.dart';
import 'package:uuid/uuid.dart';
import '../../providers/body_elements_provider.dart';
import '../../models/body_element.dart';
import '../../services/camera_service.dart';

class CameraOverlayScreen extends ConsumerStatefulWidget {
  final String elementId;

  const CameraOverlayScreen({
    super.key,
    required this.elementId,
  });

  @override
  ConsumerState<CameraOverlayScreen> createState() => _CameraOverlayScreenState();
}

class _CameraOverlayScreenState extends ConsumerState<CameraOverlayScreen> {
  CameraService? _cameraService;
  CameraController? _controller;
  bool _isInitialized = false;
  bool _isTakingPicture = false;
  double _overlayOpacity = 0.3;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _cameraService = CameraService();
    _controller = await _cameraService!.initializeCamera();
    
    if (_controller != null) {
      setState(() {
        _isInitialized = true;
      });
    }
  }

  @override
  void dispose() {
    _cameraService?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final element = ref.watch(bodyElementProvider(widget.elementId));

    if (element == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Camera')),
        body: const Center(child: Text('Element not found')),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: !_isInitialized
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              fit: StackFit.expand,
              children: [
                // Camera preview
                Center(
                  child: AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: CameraPreview(_controller!),
                  ),
                ),

                // Overlay image
                if (element.lastPhoto != null)
                  Center(
                    child: AspectRatio(
                      aspectRatio: _controller!.value.aspectRatio,
                      child: Opacity(
                        opacity: _overlayOpacity,
                        child: Image.file(
                          File(element.lastPhoto!.filePath),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                // Instructions overlay
                if (element.lastPhoto == null)
                  Center(
                    child: Container(
                      margin: const EdgeInsets.all(32),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Take First Photo\n\nPosition yourself in the frame',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                    ),
                  ),

                // Top controls
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            onPressed: () => Navigator.pop(context),
                          ),
                          const Spacer(),
                          Text(
                            element.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          const SizedBox(width: 48), // Balance the close button
                        ],
                      ),
                    ),
                  ),
                ),

                // Bottom controls
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: SafeArea(
                    child: Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Opacity slider
                          if (element.lastPhoto != null) ...[
                            Row(
                              children: [
                                const Icon(Icons.opacity, color: Colors.white),
                                Expanded(
                                  child: Slider(
                                    value: _overlayOpacity,
                                    min: 0.0,
                                    max: 1.0,
                                    onChanged: (value) {
                                      setState(() {
                                        _overlayOpacity = value;
                                      });
                                    },
                                  ),
                                ),
                                Text(
                                  '${(_overlayOpacity * 100).toInt()}%',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Capture button
                          GestureDetector(
                            onTap: _isTakingPicture ? null : _takePicture,
                            child: Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 4),
                                color: _isTakingPicture
                                    ? Colors.grey
                                    : Colors.white.withOpacity(0.3),
                              ),
                              child: _isTakingPicture
                                  ? const Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _takePicture() async {
    if (_isTakingPicture) return;

    setState(() {
      _isTakingPicture = true;
    });

    try {
      final filePath = await _cameraService!.takePicture();
      
      if (filePath != null) {
        // Create photo entry
        final photoEntry = PhotoEntry(
          id: const Uuid().v4(),
          filePath: filePath,
          timestamp: DateTime.now(),
        );

        // Add to element
        await ref.read(bodyElementsProvider.notifier).addPhotoToElement(
              widget.elementId,
              photoEntry,
            );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Photo captured successfully!'),
              duration: Duration(seconds: 2),
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error capturing photo: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isTakingPicture = false;
        });
      }
    }
  }
}

