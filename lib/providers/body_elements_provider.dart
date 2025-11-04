import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/body_element.dart';
import '../services/storage_service.dart';

// Provider for all body elements
final bodyElementsProvider = StateNotifierProvider<BodyElementsNotifier, List<BodyElement>>((ref) {
  return BodyElementsNotifier();
});

class BodyElementsNotifier extends StateNotifier<List<BodyElement>> {
  BodyElementsNotifier() : super([]) {
    loadBodyElements();
  }

  void loadBodyElements() {
    state = StorageService.getAllBodyElements();
  }

  Future<void> addBodyElement(String name) async {
    final element = BodyElement(
      id: const Uuid().v4(),
      name: name,
      photos: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await StorageService.addBodyElement(element);
    state = [...state, element];
  }

  Future<void> updateBodyElement(BodyElement element) async {
    await StorageService.updateBodyElement(element);
    state = [
      for (final e in state)
        if (e.id == element.id) element else e
    ];
  }

  Future<void> deleteBodyElement(String id) async {
    await StorageService.deleteBodyElement(id);
    state = state.where((e) => e.id != id).toList();
  }

  Future<void> addPhotoToElement(String elementId, PhotoEntry photo) async {
    final element = state.firstWhere((e) => e.id == elementId);
    element.addPhoto(photo);
    state = [...state];
  }

  Future<void> removePhotoFromElement(String elementId, String photoId) async {
    final element = state.firstWhere((e) => e.id == elementId);
    element.removePhoto(photoId);
    state = [...state];
  }

  BodyElement? getElementById(String id) {
    try {
      return state.firstWhere((e) => e.id == id);
    } catch (e) {
      return null;
    }
  }
}

// Provider for a single body element
final bodyElementProvider = Provider.family<BodyElement?, String>((ref, id) {
  final elements = ref.watch(bodyElementsProvider);
  try {
    return elements.firstWhere((e) => e.id == id);
  } catch (e) {
    return null;
  }
});

