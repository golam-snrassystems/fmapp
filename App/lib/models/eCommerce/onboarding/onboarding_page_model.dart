import 'dart:convert';

class OnboardingPageModel {
  final int id;
  final String? title;
  final String? description;
  final String? imageUrl;
  final int position;

  OnboardingPageModel({
    required this.id,
    this.title,
    this.description,
    this.imageUrl,
    required this.position,
  });

  OnboardingPageModel copyWith({
    int? id,
    String? title,
    String? description,
    String? imageUrl,
    int? position,
  }) {
    return OnboardingPageModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      position: position ?? this.position,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'position': position,
    };
  }

  factory OnboardingPageModel.fromMap(Map<String, dynamic> map) {
    return OnboardingPageModel(
      id: map['id'] as int,
      title: map['title'] != null ? map['title'] as String : null,
      description: map['description'] != null ? map['description'] as String : null,
      imageUrl: map['image_url'] != null ? map['image_url'] as String : null,
      position: map['position'] as int,
    );
  }

  String toJson() => json.encode(toMap());

  factory OnboardingPageModel.fromJson(String source) =>
      OnboardingPageModel.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'OnboardingPageModel(id: $id, title: $title, description: $description, imageUrl: $imageUrl, position: $position)';
  }

  @override
  bool operator ==(covariant OnboardingPageModel other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.description == description &&
        other.imageUrl == imageUrl &&
        other.position == position;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        description.hashCode ^
        imageUrl.hashCode ^
        position.hashCode;
  }
}
