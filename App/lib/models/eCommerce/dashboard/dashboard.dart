import 'dart:convert';

import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story_section.dart';

import '../category/category.dart' as cat;

class Dashboard {
  final List<Banner>? banners;
  final List<cat.Category>? categories;
  final List<ProductVariant>? popularProducts;
  final List<FeaturedAd>? ads;
  final List<FeaturedAd>? pushAds;
  final List<RunningFlashSale>? runningFlashSale;
  final List<SpecialCategory>? specialCategories;
  final List<StorySection>? storySections;
  final int? minDeliveryMinutes;
  final DeliveryWindow? deliveryWindow;
  final List<CityStatus>? cities;
  final String? currentCity;
  Dashboard({
    this.banners,
    this.categories,
    this.popularProducts,
    this.ads,
    this.pushAds,
    this.runningFlashSale,
    this.specialCategories,
    this.storySections,
    this.minDeliveryMinutes,
    this.deliveryWindow,
    this.cities,
    this.currentCity,
  });

  Dashboard copyWith({
    List<Banner>? banners,
    List<cat.Category>? categories,
    List<ProductVariant>? popularProducts,
    List<FeaturedAd>? ads,
    List<FeaturedAd>? pushAds,
    List<RunningFlashSale>? runningFlashSale,
    List<SpecialCategory>? specialCategories,
    List<StorySection>? storySections,
    int? minDeliveryMinutes,
    DeliveryWindow? deliveryWindow,
    List<CityStatus>? cities,
    String? currentCity,
  }) {
    return Dashboard(
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      popularProducts: popularProducts ?? this.popularProducts,
      ads: ads ?? this.ads,
      pushAds: pushAds ?? this.pushAds,
      runningFlashSale: runningFlashSale ?? this.runningFlashSale,
      specialCategories: specialCategories ?? this.specialCategories,
      storySections: storySections ?? this.storySections,
      minDeliveryMinutes: minDeliveryMinutes ?? this.minDeliveryMinutes,
      deliveryWindow: deliveryWindow ?? this.deliveryWindow,
      cities: cities ?? this.cities,
      currentCity: currentCity ?? this.currentCity,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (banners != null) 'banners': banners!.map((x) => x.toMap()).toList(),
      if (categories != null)
        'categories': categories!.map((x) => x.toMap()).toList(),
      if (popularProducts != null)
        'popularProducts': popularProducts!.map((x) => x.toMap()).toList(),
      if (ads != null) 'ads': ads!.map((x) => x.toMap()).toList(),
      if (pushAds != null) 'push_ads': pushAds!.map((x) => x.toMap()).toList(),
      if (runningFlashSale != null)
        'running_flash_sale': runningFlashSale!.map((x) => x.toMap()).toList(),
      if (specialCategories != null)
        'special_categories': specialCategories!.map((x) => x.toMap()).toList(),
      if (storySections != null)
        'story_sections': storySections!.map((x) => x.toMap()).toList(),
      if (minDeliveryMinutes != null)
        'min_delivery_minutes': minDeliveryMinutes,
      if (deliveryWindow != null) 'delivery_window': deliveryWindow!.toMap(),
      if (cities != null) 'cities': cities!.map((x) => x.toMap()).toList(),
      if (currentCity != null) 'current_city': currentCity,
    };
  }

  factory Dashboard.fromMap(Map<String, dynamic> map) {
    return Dashboard(
      banners: map['banners'] != null
          ? List<Banner>.from(
              (map['banners'] as List<dynamic>).map<Banner>(
                (x) => Banner.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      categories: map['categories'] != null
          ? List<cat.Category>.from(
              (map['categories'] as List<dynamic>).map<cat.Category>(
                (x) => cat.Category.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      popularProducts: map['popular_products'] != null
          ? List<ProductVariant>.from(
              (map['popular_products'] as List<dynamic>).map<ProductVariant>(
                (x) => ProductVariant.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      ads: map['ads'] != null
          ? List<FeaturedAd>.from(
              (map['ads'] as List<dynamic>).map<FeaturedAd>(
                (x) => FeaturedAd.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      pushAds: map['push_ads'] != null
          ? List<FeaturedAd>.from(
              (map['push_ads'] as List<dynamic>).map<FeaturedAd>(
                (x) => FeaturedAd.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      runningFlashSale: map['running_flash_sale'] != null
          ? List<RunningFlashSale>.from(
              (map['running_flash_sale'] as List<dynamic>)
                  .map<RunningFlashSale>(
                (x) => RunningFlashSale.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      specialCategories: map['special_categories'] != null
          ? List<SpecialCategory>.from(
              (map['special_categories'] as List<dynamic>).map<SpecialCategory>(
                (x) => SpecialCategory.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      storySections: map['story_sections'] != null
          ? List<StorySection>.from(
              (map['story_sections'] as List<dynamic>).map<StorySection>(
                (x) => StorySection.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      minDeliveryMinutes: map['min_delivery_minutes'] != null
          ? (map['min_delivery_minutes'] as num).toInt()
          : null,
      deliveryWindow: map['delivery_window'] != null
          ? DeliveryWindow.fromMap(map['delivery_window'])
          : null,
      cities: map['cities'] != null
          ? List<CityStatus>.from(
              (map['cities'] as List<dynamic>).map<CityStatus>(
                (x) => CityStatus.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      currentCity: map['current_city'] as String?,
    );
  }

  String toJson() => json.encode(toMap());

  factory Dashboard.fromJson(String source) =>
      Dashboard.fromMap(json.decode(source) as Map<String, dynamic>);
}

class CityStatus {
  final String name;
  final bool hasActiveEnquiry;

  CityStatus({
    required this.name,
    required this.hasActiveEnquiry,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'has_active_enquiry': hasActiveEnquiry,
    };
  }

  factory CityStatus.fromMap(Map<String, dynamic> map) {
    return CityStatus(
      name: map['name'] as String,
      hasActiveEnquiry: map['has_active_enquiry'] as bool,
    );
  }
}

class Banner {
  final int id;
  final String? title;
  final String thumbnail;
  Banner({
    required this.id,
    required this.title,
    required this.thumbnail,
  });

  Banner copyWith({
    int? id,
    String? title,
    String? thumbnail,
  }) {
    return Banner(
      id: id ?? this.id,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
    };
  }

  factory Banner.fromMap(Map<String, dynamic> map) {
    return Banner(
      id: map['id'].toInt() as int,
      title: map['title'] ?? '',
      thumbnail: map['thumbnail'] as String,
    );
  }

  String toJson() => json.encode(toMap());

  factory Banner.fromJson(String source) =>
      Banner.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() => 'Banner(id: $id, title: $title, thumbnail: $thumbnail)';

  @override
  bool operator ==(covariant Banner other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.thumbnail == thumbnail;
  }

  @override
  int get hashCode => id.hashCode ^ title.hashCode ^ thumbnail.hashCode;
}

class DeliveryWindow {
  final String name;
  final String startTime;
  final String endTime;
  final bool isTomorrow;

  DeliveryWindow({
    required this.name,
    required this.startTime,
    required this.endTime,
    required this.isTomorrow,
  });

  String get timeRange => '$startTime - $endTime';

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      'start_time': startTime,
      'end_time': endTime,
      'is_tomorrow': isTomorrow,
    };
  }

  factory DeliveryWindow.fromMap(Map<String, dynamic> map) {
    return DeliveryWindow(
      name: map['name'] ?? '',
      startTime: map['start_time'] ?? '',
      endTime: map['end_time'] ?? '',
      isTomorrow: map['is_tomorrow'] ?? false,
    );
  }
}
