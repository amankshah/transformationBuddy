import 'package:hive/hive.dart';

part 'tracking_parameter.g.dart';

@HiveType(typeId: 2)
class TrackingParameter extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String unit;

  @HiveField(3)
  TrackingFrequency frequency;

  @HiveField(4)
  List<DataEntry> entries;

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  DateTime updatedAt;

  TrackingParameter({
    required this.id,
    required this.name,
    required this.unit,
    required this.frequency,
    required this.entries,
    required this.createdAt,
    required this.updatedAt,
  });

  void addEntry(DataEntry entry) {
    entries.add(entry);
    entries.sort((a, b) => a.timestamp.compareTo(b.timestamp));
    updatedAt = DateTime.now();
    save();
  }

  void removeEntry(String entryId) {
    entries.removeWhere((entry) => entry.id == entryId);
    updatedAt = DateTime.now();
    save();
  }

  void updateDetails({String? newName, String? newUnit, TrackingFrequency? newFrequency}) {
    if (newName != null) name = newName;
    if (newUnit != null) unit = newUnit;
    if (newFrequency != null) frequency = newFrequency;
    updatedAt = DateTime.now();
    save();
  }

  // Statistics
  double? get latestValue => entries.isNotEmpty ? entries.last.value : null;
  double? get minValue => entries.isNotEmpty ? entries.map((e) => e.value).reduce((a, b) => a < b ? a : b) : null;
  double? get maxValue => entries.isNotEmpty ? entries.map((e) => e.value).reduce((a, b) => a > b ? a : b) : null;
  double? get averageValue {
    if (entries.isEmpty) return null;
    return entries.map((e) => e.value).reduce((a, b) => a + b) / entries.length;
  }
}

@HiveType(typeId: 3)
class DataEntry {
  @HiveField(0)
  String id;

  @HiveField(1)
  String parameterId;

  @HiveField(2)
  double value;

  @HiveField(3)
  DateTime timestamp;

  @HiveField(4)
  String? notes;

  DataEntry({
    required this.id,
    required this.parameterId,
    required this.value,
    required this.timestamp,
    this.notes,
  });
}

@HiveType(typeId: 4)
enum TrackingFrequency {
  @HiveField(0)
  hourly,

  @HiveField(1)
  daily,

  @HiveField(2)
  weekly,

  @HiveField(3)
  monthly,
}

extension TrackingFrequencyExtension on TrackingFrequency {
  String get displayName {
    switch (this) {
      case TrackingFrequency.hourly:
        return 'Hourly';
      case TrackingFrequency.daily:
        return 'Daily';
      case TrackingFrequency.weekly:
        return 'Weekly';
      case TrackingFrequency.monthly:
        return 'Monthly';
    }
  }
}

