class UserModel {
  final String id;
  final String name;
  final String photoPath;
  final String createdAt;

  UserModel({
    required this.id,
    required this.name,
    required this.photoPath,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'photo_path': photoPath,
        'created_at': createdAt,
      };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
        id: map['id'] as String,
        name: map['name'] as String,
        photoPath: map['photo_path'] as String,
        createdAt: map['created_at'] as String,
      );
}
