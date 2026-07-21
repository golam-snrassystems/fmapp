import 'dart:convert';

class BottomModalAd {
  final int id;
  final String? title;
  final String thumbnailUrl;
  final String modalImageUrl;
  final String clickType; // 'product', 'category', 'flash_sale', 'special_category', 'story', 'web', 'none'
  final int? targetId;
  final String? targetUrl;
  final int position;

  BottomModalAd({
    required this.id,
    this.title,
    required this.thumbnailUrl,
    required this.modalImageUrl,
    required this.clickType,
    this.targetId,
    this.targetUrl,
    required this.position,
  });

  BottomModalAd copyWith({
    int? id,
    String? title,
    String? thumbnailUrl,
    String? modalImageUrl,
    String? clickType,
    int? targetId,
    String? targetUrl,
    int? position,
  }) {
    return BottomModalAd(
      id: id ?? this.id,
      title: title ?? this.title,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      modalImageUrl: modalImageUrl ?? this.modalImageUrl,
      clickType: clickType ?? this.clickType,
      targetId: targetId ?? this.targetId,
      targetUrl: targetUrl ?? this.targetUrl,
      position: position ?? this.position,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'thumbnail_url': thumbnailUrl,
      'modal_image_url': modalImageUrl,
      'click_type': clickType,
      'target_id': targetId,
      'target_url': targetUrl,
      'position': position,
    };
  }

  factory BottomModalAd.fromMap(Map<String, dynamic> map) {
    return BottomModalAd(
      id: map['id'] as int,
      title: map['title'] as String?,
      thumbnailUrl: map['thumbnail_url'] as String,
      modalImageUrl: map['modal_image_url'] as String,
      clickType: map['click_type'] as String? ?? 'none',
      targetId: map['target_id'] != null ? int.tryParse(map['target_id'].toString()) : null,
      targetUrl: map['target_url'] as String?,
      position: map['position'] as int? ?? 0,
    );
  }

  String toJson() => json.encode(toMap());

  factory BottomModalAd.fromJson(String source) => BottomModalAd.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'BottomModalAd(id: $id, title: $title, thumbnailUrl: $thumbnailUrl, modalImageUrl: $modalImageUrl, clickType: $clickType, targetId: $targetId, targetUrl: $targetUrl, position: $position)';
  }

  @override
  bool operator ==(covariant BottomModalAd other) {
    if (identical(this, other)) return true;
  
    return 
      other.id == id &&
      other.title == title &&
      other.thumbnailUrl == thumbnailUrl &&
      other.modalImageUrl == modalImageUrl &&
      other.clickType == clickType &&
      other.targetId == targetId &&
      other.targetUrl == targetUrl &&
      other.position == position;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      title.hashCode ^
      thumbnailUrl.hashCode ^
      modalImageUrl.hashCode ^
      clickType.hashCode ^
      targetId.hashCode ^
      targetUrl.hashCode ^
      position.hashCode;
  }
}
