import 'package:fishmongers/models/eCommerce/product/preference_category_data.dart';

/// Model for preference category group
/// Contains a group with multiple categories and their products
class PreferenceCategoryGroup {
  final int groupId;
  final String groupName;
  final List<PreferenceCategoryData> categories;

  PreferenceCategoryGroup({
    required this.groupId,
    required this.groupName,
    required this.categories,
  });

  factory PreferenceCategoryGroup.fromJson(Map<String, dynamic> json) {
    return PreferenceCategoryGroup(
      groupId: json['group_id'] ?? 0,
      groupName: json['group_name'] ?? '',
      categories: (json['categories'] as List<dynamic>?)
              ?.map((categoryJson) =>
                  PreferenceCategoryData.fromJson(categoryJson))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'group_id': groupId,
      'group_name': groupName,
      'categories': categories.map((category) => category.toJson()).toList(),
    };
  }
}
