class Blog {
  final int id;
  final String? title;
  final String? description;
  final String? imageUrl;
  final String? externalUrl;

  Blog({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.externalUrl,
  });

  factory Blog.fromJson(Map<String, dynamic> json) {
    return Blog(
      id: json['id'] as int,
      title: json['title'] as String?,
      description: json['description'] as String?,
      imageUrl: json['image_url'] as String?,
      externalUrl: json['external_url'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'external_url': externalUrl,
    };
  }
}
