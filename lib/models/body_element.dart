import 'package:hive/hive.dart';

part 'body_element.g.dart';

@HiveType(typeId: 0)
class BodyElement extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<PhotoEntry> photos;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  BodyElement({
    required this.id,
    required this.name,
    required this.photos,
    required this.createdAt,
    required this.updatedAt,
  });

  void addPhoto(PhotoEntry photo) {
    photos.add(photo);
    updatedAt = DateTime.now();
    save();
  }

  void removePhoto(String photoId) {
    photos.removeWhere((photo) => photo.id == photoId);
    updatedAt = DateTime.now();
    save();
  }

  PhotoEntry? get lastPhoto => photos.isNotEmpty ? photos.last : null;
}

@HiveType(typeId: 1)
class PhotoEntry {
  @HiveField(0)
  String id;

  @HiveField(1)
  String filePath;

  @HiveField(2)
  DateTime timestamp;

  @HiveField(3)
  String? notes;

  PhotoEntry({
    required this.id,
    required this.filePath,
    required this.timestamp,
    this.notes,
  });
}

