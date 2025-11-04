import 'package:hive/hive.dart';

part 'body_element.g.dart';

@HiveType(typeId: 0)
class BodyElement {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<String> photoPaths;

  @HiveField(3)
  final DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  String? description;

  BodyElement({
    required this.id,
    required this.name,
    List<String>? photoPaths,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.description,
  })  : photoPaths = photoPaths ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  BodyElement copyWith({
    String? id,
    String? name,
    List<String>? photoPaths,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? description,
  }) {
    return BodyElement(
      id: id ?? this.id,
      name: name ?? this.name,
      photoPaths: photoPaths ?? this.photoPaths,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      description: description ?? this.description,
    );
  }

  void addPhoto(String path) {
    photoPaths.add(path);
    updatedAt = DateTime.now();
  }

  void removePhoto(String path) {
    photoPaths.remove(path);
    updatedAt = DateTime.now();
  }

  String? get lastPhotoPath {
    return photoPaths.isEmpty ? null : photoPaths.last;
  }

  int get photoCount => photoPaths.length;
}

