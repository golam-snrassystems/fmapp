import 'dart:convert';

class RibbonBanner {
  final int id;
  final String text;
  final String backgroundColor;
  final String textColor;
  final bool isActive;
  final bool isClickable;
  final String clickType; // 'products' or 'page'
  final String? targetPage;
  final int? targetPageId;
  final List<int> variantIds;
  final List<int> productIds;

  RibbonBanner({
    required this.id,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    required this.isActive,
    required this.isClickable,
    required this.clickType,
    this.targetPage,
    this.targetPageId,
    this.variantIds = const [],
    this.productIds = const [],
  });

  /// Returns true if this ribbon should be clickable
  bool get shouldBeClickable {
    if (!isClickable) return false;

    if (clickType == 'products') {
      return variantIds.isNotEmpty || productIds.isNotEmpty;
    }
    // For page navigation, clickable if target is set
    return targetPage != null && targetPageId != null;
  }

  RibbonBanner copyWith({
    int? id,
    String? text,
    String? backgroundColor,
    String? textColor,
    bool? isActive,
    bool? isClickable,
    String? clickType,
    String? targetPage,
    int? targetPageId,
    List<int>? variantIds,
    List<int>? productIds,
  }) {
    return RibbonBanner(
      id: id ?? this.id,
      text: text ?? this.text,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      isActive: isActive ?? this.isActive,
      isClickable: isClickable ?? this.isClickable,
      clickType: clickType ?? this.clickType,
      targetPage: targetPage ?? this.targetPage,
      targetPageId: targetPageId ?? this.targetPageId,
      variantIds: variantIds ?? this.variantIds,
      productIds: productIds ?? this.productIds,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'text': text,
      'background_color': backgroundColor,
      'text_color': textColor,
      'is_active': isActive,
      'is_clickable': isClickable,
      'click_type': clickType,
      'target_page': targetPage,
      'target_page_id': targetPageId,
      'variant_ids': variantIds,
      'product_ids': productIds,
    };
  }

  factory RibbonBanner.fromMap(Map<String, dynamic> map) {
    List<int> parseIds(dynamic value) {
      if (value == null) return [];
      if (value is List) {
        return value
            .map((e) {
              if (e is int) return e;
              if (e is String) return int.tryParse(e) ?? 0;
              return 0;
            })
            .where((id) => id > 0)
            .toList();
      }
      return [];
    }

    int? parseTargetPageId(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    return RibbonBanner(
      id: map['id'] as int,
      text: map['text'] as String? ?? '',
      backgroundColor: map['background_color'] as String? ?? '#FF0000',
      textColor: map['text_color'] as String? ?? '#FFFFFF',
      isActive: map['is_active'] as bool? ?? true,
      isClickable: map['is_clickable'] as bool? ?? true,
      clickType: map['click_type'] as String? ?? 'products',
      targetPage: map['target_page'] as String?,
      targetPageId: parseTargetPageId(map['target_page_id']),
      variantIds: parseIds(map['variant_ids']),
      productIds: parseIds(map['product_ids']),
    );
  }

  String toJson() => json.encode(toMap());

  factory RibbonBanner.fromJson(String source) =>
      RibbonBanner.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'RibbonBanner(id: $id, text: $text, backgroundColor: $backgroundColor, textColor: $textColor, isActive: $isActive, isClickable: $isClickable, clickType: $clickType, targetPage: $targetPage, targetPageId: $targetPageId)';
  }

  @override
  bool operator ==(covariant RibbonBanner other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.text == text &&
        other.backgroundColor == backgroundColor &&
        other.textColor == textColor &&
        other.isActive == isActive &&
        other.isClickable == isClickable &&
        other.clickType == clickType &&
        other.targetPage == targetPage &&
        other.targetPageId == targetPageId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        text.hashCode ^
        backgroundColor.hashCode ^
        textColor.hashCode ^
        isActive.hashCode ^
        isClickable.hashCode ^
        clickType.hashCode ^
        targetPage.hashCode ^
        targetPageId.hashCode;
  }
}
