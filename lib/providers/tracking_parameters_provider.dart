import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/tracking_parameter.dart';
import '../services/storage_service.dart';

// Provider for all tracking parameters
final trackingParametersProvider = StateNotifierProvider<TrackingParametersNotifier, List<TrackingParameter>>((ref) {
  return TrackingParametersNotifier();
});

class TrackingParametersNotifier extends StateNotifier<List<TrackingParameter>> {
  TrackingParametersNotifier() : super([]) {
    loadTrackingParameters();
  }

  void loadTrackingParameters() {
    state = StorageService.getAllTrackingParameters();
  }

  Future<void> addTrackingParameter({
    required String name,
    required String unit,
    required TrackingFrequency frequency,
  }) async {
    final parameter = TrackingParameter(
      id: const Uuid().v4(),
      name: name,
      unit: unit,
      frequency: frequency,
      entries: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await StorageService.addTrackingParameter(parameter);
    state = [...state, parameter];
  }

  Future<void> updateTrackingParameter(TrackingParameter parameter) async {
    await StorageService.updateTrackingParameter(parameter);
    state = [
      for (final p in state)
        if (p.id == parameter.id) parameter else p
    ];
  }

  Future<void> updateParameterDetails({
    required String id,
    String? name,
    String? unit,
    TrackingFrequency? frequency,
  }) async {
    final parameter = state.firstWhere((p) => p.id == id);
    parameter.updateDetails(
      newName: name,
      newUnit: unit,
      newFrequency: frequency,
    );
    state = [...state];
  }

  Future<void> deleteTrackingParameter(String id) async {
    await StorageService.deleteTrackingParameter(id);
    state = state.where((p) => p.id != id).toList();
  }

  Future<void> addDataEntry(String parameterId, DataEntry entry) async {
    final parameter = state.firstWhere((p) => p.id == parameterId);
    parameter.addEntry(entry);
    state = [...state];
  }

  Future<void> removeDataEntry(String parameterId, String entryId) async {
    final parameter = state.firstWhere((p) => p.id == parameterId);
    parameter.removeEntry(entryId);
    state = [...state];
  }

  TrackingParameter? getParameterById(String id) {
    try {
      return state.firstWhere((p) => p.id == id);
    } catch (e) {
      return null;
    }
  }
}

// Provider for a single tracking parameter
final trackingParameterProvider = Provider.family<TrackingParameter?, String>((ref, id) {
  final parameters = ref.watch(trackingParametersProvider);
  try {
    return parameters.firstWhere((p) => p.id == id);
  } catch (e) {
    return null;
  }
});

