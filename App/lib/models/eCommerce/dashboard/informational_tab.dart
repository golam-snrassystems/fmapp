import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

class InformationalTab {
  final int id;
  final String title;
  final String? thumbnail;
  final int order;
  final bool showHeader;
  final bool isClickable;
  final List<InformationalSection>? sections;

  InformationalTab({
    required this.id,
    required this.title,
    this.thumbnail,
    required this.order,
    this.showHeader = true,
    this.isClickable = true,
    this.sections,
  });

  factory InformationalTab.fromJson(Map<String, dynamic> json) {
    return InformationalTab(
      id: json['id'],
      title: json['title'],
      thumbnail: json['thumbnail'],
      order: json['order'] ?? 0,
      showHeader: json['show_header'] ?? true,
      isClickable: json['is_clickable'] ?? true,
      sections: json['sections'] != null
          ? (json['sections'] as List)
              .map((i) => InformationalSection.fromJson(i))
              .toList()
          : null,
    );
  }
}

class InformationalSection {
  final int id;
  final String templateType;
  final String? image;
  final String? actionType;
  final String? actionId;
  final int paddingTop;
  final int paddingBottom;
  final int paddingLeft;
  final int paddingRight;
  final int itemGap;
  final int itemsPerRow;
  final int sectionHeight;
  final int order;
  final List<InformationalSectionItem> items;
  final Map<String, dynamic>? content;

  InformationalSection({
    required this.id,
    required this.templateType,
    this.image,
    this.actionType,
    this.actionId,
    this.paddingTop = 0,
    this.paddingBottom = 0,
    this.paddingLeft = 16,
    this.paddingRight = 16,
    this.itemGap = 12,
    this.itemsPerRow = 1,
    this.sectionHeight = 200,
    required this.order,
    this.items = const [],
    this.content,
  });

  factory InformationalSection.fromJson(Map<String, dynamic> json) {
    return InformationalSection(
      id: json['id'],
      templateType: json['template_type'],
      image: json['image'],
      actionType: json['action_type'],
      actionId: json['action_id'],
      paddingTop: json['padding_top'] ?? 0,
      paddingBottom: json['padding_bottom'] ?? 0,
      paddingLeft: json['padding_left'] ?? 16,
      paddingRight: json['padding_right'] ?? 16,
      itemGap: json['item_gap'] ?? 12,
      itemsPerRow: json['items_per_row'] ?? 1,
      sectionHeight: json['section_height'] ?? 200,
      order: json['order'] ?? 0,
      items: json['items'] != null
          ? (json['items'] as List)
              .map((i) => InformationalSectionItem.fromJson(i))
              .toList()
          : [],
      content: json['content'],
    );
  }
}

class InformationalSectionItem {
  final int id;
  final String? image;
  final String? actionType;
  final String? actionId;
  final int order;
  final ProductVariant? product;
  final List<ProductVariant>? products;

  InformationalSectionItem({
    required this.id,
    this.image,
    this.actionType,
    this.actionId,
    required this.order,
    this.product,
    this.products,
  });

  factory InformationalSectionItem.fromJson(Map<String, dynamic> json) {
    return InformationalSectionItem(
      id: json['id'],
      image: json['image'],
      actionType: json['action_type'],
      actionId: json['action_id'],
      order: json['order'] ?? 0,
      product: json['product'] != null
          ? ProductVariant.fromMap(json['product'])
          : null,
      products: json['products'] != null
          ? (json['products'] as List)
              .map((i) => ProductVariant.fromMap(i))
              .toList()
          : null,
    );
  }
}
