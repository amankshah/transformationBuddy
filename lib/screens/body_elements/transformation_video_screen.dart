import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';
import '../../providers/body_elements_provider.dart';
import '../../services/image_processing_service.dart';

class TransformationVideoScreen extends ConsumerStatefulWidget {
  final String elementId;

  const TransformationVideoScreen({
    super.key,
    required this.elementId,
  });

  @override
  ConsumerState<TransformationVideoScreen> createState() => _TransformationVideoScreenState();
}

class _TransformationVideoScreenState extends ConsumerState<TransformationVideoScreen> {
  bool _isGenerating = false;
  String? _generatedVideoPath;
  int _framesPerSecond = 2;

  @override
  Widget build(BuildContext context) {
    final element = ref.watch(bodyElementProvider(widget.elementId));

    if (element == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Transformation Video')),
        body: const Center(child: Text('Element not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transformation Video'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      element.name,
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${element.photos.length} photos',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // FPS selector
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Frames Per Second',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: Slider(
                            value: _framesPerSecond.toDouble(),
                            min: 1,
                            max: 10,
                            divisions: 9,
                            label: '$_framesPerSecond FPS',
                            onChanged: _isGenerating ? null : (value) {
                              setState(() {
                                _framesPerSecond = value.toInt();
                              });
                            },
                          ),
                        ),
                        Text(
                          '$_framesPerSecond',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ],
                    ),
                    Text(
                      'Higher FPS = Faster playback',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                          ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Generate buttons
            if (_generatedVideoPath == null) ...[
              ElevatedButton.icon(
                onPressed: _isGenerating ? null : () => _generateVideo(element, false),
                icon: _isGenerating
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.video_library),
                label: Text(_isGenerating ? 'Generating Video...' : 'Generate Video (MP4)'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _isGenerating ? null : () => _generateVideo(element, true),
                icon: const Icon(Icons.gif),
                label: const Text('Generate GIF'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ] else ...[
              // Success message and actions
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          'Video generated successfully!',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _saveToGallery,
                icon: const Icon(Icons.save_alt),
                label: const Text('Save to Gallery'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _generatedVideoPath = null;
                  });
                },
                icon: const Icon(Icons.refresh),
                label: const Text('Generate Another'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ],

            const Spacer(),

            // Info text
            Text(
              'The video will show your transformation progress from first to latest photo.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                  ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateVideo(dynamic element, bool isGif) async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final imagePaths = element.photos.map<String>((photo) => photo.filePath).toList();
      
      String? outputPath;
      if (isGif) {
        outputPath = await ImageProcessingService.generateGif(
          imagePaths,
          framesPerSecond: _framesPerSecond,
        );
      } else {
        outputPath = await ImageProcessingService.generateVideo(
          imagePaths,
          framesPerSecond: _framesPerSecond,
        );
      }

      if (outputPath != null && mounted) {
        setState(() {
          _generatedVideoPath = outputPath;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${isGif ? 'GIF' : 'Video'} generated successfully!'),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate ${isGif ? 'GIF' : 'video'}'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  Future<void> _saveToGallery() async {
    if (_generatedVideoPath == null) return;

    try {
      final file = File(_generatedVideoPath!);
      final bytes = await file.readAsBytes();
      
      final result = await ImageGallerySaver.saveFile(
        _generatedVideoPath!,
        isReturnPathOfIOS: true,
      );

      if (mounted) {
        if (result['isSuccess'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Saved to gallery!')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Failed to save to gallery'),
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

