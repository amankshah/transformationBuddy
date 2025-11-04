import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../models/body_element.dart';
import '../models/tracking_parameter.dart';

class StorageService {
  static const String bodyElementsBox = 'body_elements';
  static const String trackingParametersBox = 'tracking_parameters';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    Hive.registerAdapter(BodyElementAdapter());
    Hive.registerAdapter(PhotoEntryAdapter());
    Hive.registerAdapter(TrackingParameterAdapter());
    Hive.registerAdapter(DataEntryAdapter());
    Hive.registerAdapter(TrackingFrequencyAdapter());

    // Open boxes
    await Hive.openBox<BodyElement>(bodyElementsBox);
    await Hive.openBox<TrackingParameter>(trackingParametersBox);
  }

  // Body Elements Operations
  static Box<BodyElement> get bodyElementsBoxInstance => Hive.box<BodyElement>(bodyElementsBox);

  static Future<void> addBodyElement(BodyElement element) async {
    await bodyElementsBoxInstance.put(element.id, element);
  }

  static Future<void> updateBodyElement(BodyElement element) async {
    element.updatedAt = DateTime.now();
    await element.save();
  }

  static Future<void> deleteBodyElement(String id) async {
    await bodyElementsBoxInstance.delete(id);
  }

  static BodyElement? getBodyElement(String id) {
    return bodyElementsBoxInstance.get(id);
  }

  static List<BodyElement> getAllBodyElements() {
    return bodyElementsBoxInstance.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Tracking Parameters Operations
  static Box<TrackingParameter> get trackingParametersBoxInstance => 
      Hive.box<TrackingParameter>(trackingParametersBox);

  static Future<void> addTrackingParameter(TrackingParameter parameter) async {
    await trackingParametersBoxInstance.put(parameter.id, parameter);
  }

  static Future<void> updateTrackingParameter(TrackingParameter parameter) async {
    parameter.updatedAt = DateTime.now();
    await parameter.save();
  }

  static Future<void> deleteTrackingParameter(String id) async {
    await trackingParametersBoxInstance.delete(id);
  }

  static TrackingParameter? getTrackingParameter(String id) {
    return trackingParametersBoxInstance.get(id);
  }

  static List<TrackingParameter> getAllTrackingParameters() {
    return trackingParametersBoxInstance.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  // Cleanup
  static Future<void> close() async {
    await Hive.close();
  }
}

