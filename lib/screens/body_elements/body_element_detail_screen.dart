import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/body_elements_provider.dart';
import '../../models/body_element.dart';
import 'camera_overlay_screen.dart';
import 'photo_gallery_screen.dart';
import 'transformation_video_screen.dart';

class BodyElementDetailScreen extends ConsumerWidget {
  final String elementId;

  const BodyElementDetailScreen({
    super.key,
    required this.elementId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final element = ref.watch(bodyElementProvider(elementId));

    if (element == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Element Not Found')),
        body: const Center(child: Text('Element not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(element.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref, element),
          ),
        ],
      ),
      body: Column(
        children: [
          // Photo count and actions
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Total Photos',
                    element.photos.length.toString(),
                    Icons.photo_library,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    context,
                    'Days Tracking',
                    _calculateDaysTracking(element).toString(),
                    Icons.calendar_today,
                  ),
                ),
              ],
            ),
          ),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openCamera(context, element),
                  icon: const Icon(Icons.camera_alt),
                  label: Text(
                    element.photos.isEmpty
                        ? 'Take First Photo'
                        : 'Take New Photo',
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                  ),
                ),
                const SizedBox(height: 12),
                if (element.photos.length > 1)
                  OutlinedButton.icon(
                    onPressed: () => _generateTransformationVideo(context, element),
                    icon: const Icon(Icons.video_library),
                    label: const Text('Generate Transformation Video'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 56),
                    ),
                  ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Photo grid
          Expanded(
            child: element.photos.isEmpty
                ? _buildEmptyPhotos(context)
                : _buildPhotoGrid(context, element),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyPhotos(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_a_photo,
            size: 80,
            color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          ),
          const SizedBox(height: 16),
          Text(
            'No photos yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'Take your first photo to start tracking',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoGrid(BuildContext context, BodyElement element) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemCount: element.photos.length,
      itemBuilder: (context, index) {
        final photo = element.photos[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PhotoGalleryScreen(
                  elementId: elementId,
                  initialIndex: index,
                ),
              ),
            );
          },
          child: Hero(
            tag: photo.id,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(photo.filePath),
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      },
    );
  }

  int _calculateDaysTracking(BodyElement element) {
    if (element.photos.isEmpty) return 0;
    final firstDate = element.photos.first.timestamp;
    final lastDate = element.photos.last.timestamp;
    return lastDate.difference(firstDate).inDays;
  }

  void _openCamera(BuildContext context, BodyElement element) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CameraOverlayScreen(elementId: elementId),
      ),
    );
  }

  void _generateTransformationVideo(BuildContext context, BodyElement element) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransformationVideoScreen(elementId: elementId),
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, BodyElement element) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Element'),
        content: Text('Are you sure you want to delete "${element.name}"? This will also delete all photos.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(bodyElementsProvider.notifier).deleteBodyElement(element.id);
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Close detail screen
            },
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

