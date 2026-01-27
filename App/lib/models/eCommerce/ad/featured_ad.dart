import 'dart:convert';

class FeaturedAd {
  final int id;
  final String title;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final List<int> variantIds;
  final bool isActive;

  FeaturedAd({
    required this.id,
    required this.title,
    required this.mediaUrl,
    required this.mediaType,
    required this.variantIds,
    required this.isActive,
  });

  FeaturedAd copyWith({
    int? id,
    String? title,
    String? mediaUrl,
    String? mediaType,
    List<int>? variantIds,
    bool? isActive,
  }) {
    return FeaturedAd(
      id: id ?? this.id,
      title: title ?? this.title,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      variantIds: variantIds ?? this.variantIds,
      isActive: isActive ?? this.isActive,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'variant_ids': variantIds,
      'is_active': isActive,
    };
  }

  factory FeaturedAd.fromMap(Map<String, dynamic> map) {
    // Safely convert variant_ids to List<int>, handling both int and string types
    List<int> parseVariantIds(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value.map((e) {
          if (e is int) return e;
          if (e is String) return int.tryParse(e) ?? 0;
          return 0;
        }).where((id) => id > 0).toList();
      }
      return [];
    }

    return FeaturedAd(
      id: map['id'] as int,
      title: map['title'] as String? ?? '',
      mediaUrl: map['media_url'] as String,
      mediaType: map['media_type'] as String? ?? 'image',
      variantIds: parseVariantIds(map['variant_ids']),
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  String toJson() => json.encode(toMap());

  factory FeaturedAd.fromJson(String source) =>
      FeaturedAd.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'FeaturedAd(id: $id, title: $title, mediaUrl: $mediaUrl, mediaType: $mediaType, variantIds: $variantIds, isActive: $isActive)';
  }

  @override
  bool operator ==(covariant FeaturedAd other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.mediaUrl == mediaUrl &&
        other.mediaType == mediaType &&
        other.isActive == isActive;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        mediaUrl.hashCode ^
        mediaType.hashCode ^
        isActive.hashCode;
  }
}
