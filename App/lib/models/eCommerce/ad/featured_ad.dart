import 'dart:convert';

class FeaturedAd {
  final int id;
  final String title;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final List<int> variantIds;
  final List<int> productIds;
  final bool isActive;
  final bool useAsPush;
  final bool showAsIcon;
  final String clickType; // 'products' or 'page'
  final String?
      targetPage; // 'category', 'flash_sale', 'special_category', 'blog', 'story'
  final int? targetPageId;
  final bool isClickableConfig;

  FeaturedAd({
    required this.id,
    required this.title,
    required this.mediaUrl,
    required this.mediaType,
    required this.variantIds,
    this.productIds = const [],
    required this.isActive,
    required this.useAsPush,
    this.showAsIcon = false,
    required this.clickType,
    this.targetPage,
    this.targetPageId,
    this.isClickableConfig = true,
  });

  /// Returns true if this ad should be clickable
  bool get isClickable {
    if (!isClickableConfig) return false;

    if (clickType == 'products') {
      return variantIds.isNotEmpty || productIds.isNotEmpty;
    }
    // For page navigation, clickable if target is set
    return targetPage != null && targetPageId != null;
  }

  FeaturedAd copyWith({
    int? id,
    String? title,
    String? mediaUrl,
    String? mediaType,
    List<int>? variantIds,
    List<int>? productIds,
    bool? isActive,
    bool? useAsPush,
    bool? showAsIcon,
    String? clickType,
    String? targetPage,
    int? targetPageId,
    bool? isClickableConfig,
  }) {
    return FeaturedAd(
      id: id ?? this.id,
      title: title ?? this.title,
      mediaUrl: mediaUrl ?? this.mediaUrl,
      mediaType: mediaType ?? this.mediaType,
      variantIds: variantIds ?? this.variantIds,
      productIds: productIds ?? this.productIds,
      isActive: isActive ?? this.isActive,
      useAsPush: useAsPush ?? this.useAsPush,
      showAsIcon: showAsIcon ?? this.showAsIcon,
      clickType: clickType ?? this.clickType,
      targetPage: targetPage ?? this.targetPage,
      targetPageId: targetPageId ?? this.targetPageId,
      isClickableConfig: isClickableConfig ?? this.isClickableConfig,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'variant_ids': variantIds,
      'product_ids': productIds,
      'is_active': isActive,
      'use_as_push': useAsPush,
      'show_as_icon': showAsIcon,
      'click_type': clickType,
      'target_page': targetPage,
      'target_page_id': targetPageId,
      'is_clickable': isClickableConfig,
    };
  }

  factory FeaturedAd.fromMap(Map<String, dynamic> map) {
    // Safely convert variant_ids to List<int>, handling both int and string types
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

    // Parse target_page_id which could be int or String
    int? parseTargetPageId(dynamic value) {
      if (value == null) return null;
      if (value is int) return value;
      if (value is String) return int.tryParse(value);
      return null;
    }

    return FeaturedAd(
      id: map['id'] as int,
      title: map['title'] as String? ?? '',
      mediaUrl: map['media_url'] as String,
      mediaType: map['media_type'] as String? ?? 'image',
      variantIds: parseIds(map['variant_ids']),
      productIds: parseIds(map['product_ids']),
      isActive: map['is_active'] as bool? ?? true,
      useAsPush: map['use_as_push'] as bool? ?? false,
      showAsIcon: map['show_as_icon'] as bool? ?? false,
      clickType: map['click_type'] as String? ?? 'products',
      targetPage: map['target_page'] as String?,
      targetPageId: parseTargetPageId(map['target_page_id']),
      isClickableConfig: map['is_clickable'] as bool? ?? true,
    );
  }

  String toJson() => json.encode(toMap());

  factory FeaturedAd.fromJson(String source) =>
      FeaturedAd.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() {
    return 'FeaturedAd(id: $id, title: $title, mediaUrl: $mediaUrl, mediaType: $mediaType, variantIds: $variantIds, productIds: $productIds, isActive: $isActive, useAsPush: $useAsPush, showAsIcon: $showAsIcon, clickType: $clickType, targetPage: $targetPage, targetPageId: $targetPageId, isClickableConfig: $isClickableConfig)';
  }

  @override
  bool operator ==(covariant FeaturedAd other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.mediaUrl == mediaUrl &&
        other.mediaType == mediaType &&
        other.isActive == isActive &&
        other.useAsPush == useAsPush &&
        other.showAsIcon == showAsIcon &&
        other.clickType == clickType &&
        other.targetPage == targetPage &&
        other.targetPageId == targetPageId;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        title.hashCode ^
        mediaUrl.hashCode ^
        mediaType.hashCode ^
        isActive.hashCode ^
        useAsPush.hashCode ^
        showAsIcon.hashCode ^
        clickType.hashCode ^
        targetPage.hashCode ^
        targetPageId.hashCode;
  }
}
