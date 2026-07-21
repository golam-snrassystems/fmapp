import 'dart:convert';
import 'package:flutter/foundation.dart';

class ScrollingSection {
  final int id;
  final String title;
  final int position;
  final int height;
  final List<ScrollingSectionItem> items;

  ScrollingSection({
    required this.id,
    required this.title,
    required this.position,
    this.height = 100,
    required this.items,
  });

  ScrollingSection copyWith({
    int? id,
    String? title,
    int? position,
    int? height,
    List<ScrollingSectionItem>? items,
  }) {
    return ScrollingSection(
      id: id ?? this.id,
      title: title ?? this.title,
      position: position ?? this.position,
      height: height ?? this.height,
      items: items ?? this.items,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'position': position,
      'height': height,
      'items': items.map((x) => x.toMap()).toList(),
    };
  }

  factory ScrollingSection.fromMap(Map<String, dynamic> map) {
    return ScrollingSection(
      id: (map['id'] as num).toInt(),
      title: map['title'] as String,
      position: (map['position'] as num).toInt(),
      height: map['height'] != null ? (map['height'] as num).toInt() : 100,
      items: List<ScrollingSectionItem>.from(
        (map['items'] as List<dynamic>).map<ScrollingSectionItem>(
          (x) => ScrollingSectionItem.fromMap(x as Map<String, dynamic>),
        ),
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory ScrollingSection.fromJson(String source) =>
      ScrollingSection.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ScrollingSection(id: $id, title: $title, position: $position, items: $items)';
  }

  @override
  bool operator ==(covariant ScrollingSection other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.position == position &&
        listEquals(other.items, items);
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        position.hashCode ^
        Object.hashAll(items);
  }
}

class ScrollingSectionItem {
  final int id;
  final String image;
  final bool isClickable;
  final String? clickType;
  final String? targetPage;
  final String? targetPageId;
  final int position;

  ScrollingSectionItem({
    required this.id,
    required this.image,
    required this.isClickable,
    this.clickType,
    this.targetPage,
    this.targetPageId,
    required this.position,
  });

  ScrollingSectionItem copyWith({
    int? id,
    String? image,
    bool? isClickable,
    String? clickType,
    String? targetPage,
    String? targetPageId,
    int? position,
  }) {
    return ScrollingSectionItem(
      id: id ?? this.id,
      image: image ?? this.image,
      isClickable: isClickable ?? this.isClickable,
      clickType: clickType ?? this.clickType,
      targetPage: targetPage ?? this.targetPage,
      targetPageId: targetPageId ?? this.targetPageId,
      position: position ?? this.position,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'image': image,
      'is_clickable': isClickable,
      'click_type': clickType,
      'target_page': targetPage,
      'target_page_id': targetPageId,
      'position': position,
    };
  }

  factory ScrollingSectionItem.fromMap(Map<String, dynamic> map) {
    return ScrollingSectionItem(
      id: (map['id'] as num).toInt(),
      image: map['image'] as String,
      isClickable: map['is_clickable'] as bool,
      clickType: map['click_type'] as String?,
      targetPage: map['target_page'] as String?,
      targetPageId: map['target_page_id']?.toString(), // Ensure string if it comes as int
      position: (map['position'] as num).toInt(),
    );
  }

  String toJson() => json.encode(toMap());

  factory ScrollingSectionItem.fromJson(String source) =>
      ScrollingSectionItem.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'ScrollingSectionItem(id: $id, image: $image, isClickable: $isClickable, clickType: $clickType, targetPage: $targetPage, targetPageId: $targetPageId, position: $position)';
  }

  @override
  bool operator ==(covariant ScrollingSectionItem other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.image == image &&
        other.isClickable == isClickable &&
        other.clickType == clickType &&
        other.targetPage == targetPage &&
        other.targetPageId == targetPageId &&
        other.position == position;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        image.hashCode ^
        isClickable.hashCode ^
        clickType.hashCode ^
        targetPage.hashCode ^
        targetPageId.hashCode ^
        position.hashCode;
  }
}
