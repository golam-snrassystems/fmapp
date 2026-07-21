import 'dart:convert';

import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/models/eCommerce/ad/bottom_modal_ad.dart';
import 'package:fishmongers/models/eCommerce/ribbon_banner/ribbon_banner.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story_section.dart';
import 'package:fishmongers/models/eCommerce/dashboard/dashboard_section.dart';
import 'package:fishmongers/models/eCommerce/dashboard/informational_tab.dart';
import 'package:fishmongers/models/eCommerce/dashboard/scrolling_section.dart';

export 'package:fishmongers/models/eCommerce/dashboard/scrolling_section.dart';
export 'package:fishmongers/models/eCommerce/dashboard/story.dart';
export 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
export 'package:fishmongers/models/eCommerce/dashboard/story_section.dart';
export 'package:fishmongers/models/eCommerce/dashboard/dashboard_section.dart';
export 'package:fishmongers/models/eCommerce/category/price_category.dart';
export 'package:fishmongers/models/eCommerce/dashboard/informational_tab.dart';

import '../category/category.dart' as cat;
import '../category/price_category.dart';

class Dashboard {
  final List<Banner>? banners;
  final List<cat.Category>? categories;
  final List<PriceCategory>? priceCategories;
  final List<ProductVariant>? popularProducts;
  final List<FeaturedAd>? ads;
  final List<FeaturedAd>? pushAds;
  final List<RibbonBanner>? ribbonBanners;
  final List<RunningFlashSale>? runningFlashSale;
  final List<SpecialCategory>? specialCategories;
  final List<StorySection>? storySections;
  final int? minDeliveryMinutes;
  final DeliveryWindow? deliveryWindow;
  final List<CityStatus>? cities;
  final String? currentCity;
  final RecipeSettings? recipeSettings;
  final Map<String, dynamic>? homePageSettings;
  final List<DashboardSection>? layout;
  final List<InformationalTab>? informationalTabs;
  final List<ScrollingSection>? scrollingSections;
  final List<BottomModalAd>? bottomModalAds;

  Dashboard({
    this.banners,
    this.categories,
    this.priceCategories,
    this.popularProducts,
    this.ads,
    this.pushAds,
    this.ribbonBanners,
    this.runningFlashSale,
    this.specialCategories,
    this.storySections,
    this.minDeliveryMinutes,
    this.deliveryWindow,
    this.cities,
    this.currentCity,
    this.recipeSettings,
    this.homePageSettings,
    this.layout,
    this.informationalTabs,
    this.scrollingSections,
    this.bottomModalAds,
  });

  Dashboard copyWith({
    List<Banner>? banners,
    List<cat.Category>? categories,
    List<PriceCategory>? priceCategories,
    List<ProductVariant>? popularProducts,
    List<FeaturedAd>? ads,
    List<FeaturedAd>? pushAds,
    List<RibbonBanner>? ribbonBanners,
    List<RunningFlashSale>? runningFlashSale,
    List<SpecialCategory>? specialCategories,
    List<StorySection>? storySections,
    int? minDeliveryMinutes,
    DeliveryWindow? deliveryWindow,
    List<CityStatus>? cities,
    String? currentCity,
    RecipeSettings? recipeSettings,
    Map<String, dynamic>? homePageSettings,
    List<DashboardSection>? layout,
    List<InformationalTab>? informationalTabs,
    List<ScrollingSection>? scrollingSections,
    List<BottomModalAd>? bottomModalAds,
  }) {
    return Dashboard(
      banners: banners ?? this.banners,
      categories: categories ?? this.categories,
      priceCategories: priceCategories ?? this.priceCategories,
      popularProducts: popularProducts ?? this.popularProducts,
      ads: ads ?? this.ads,
      pushAds: pushAds ?? this.pushAds,
      ribbonBanners: ribbonBanners ?? this.ribbonBanners,
      runningFlashSale: runningFlashSale ?? this.runningFlashSale,
      specialCategories: specialCategories ?? this.specialCategories,
      storySections: storySections ?? this.storySections,
      minDeliveryMinutes: minDeliveryMinutes ?? this.minDeliveryMinutes,
      deliveryWindow: deliveryWindow ?? this.deliveryWindow,
      cities: cities ?? this.cities,
      currentCity: currentCity ?? this.currentCity,
      recipeSettings: recipeSettings ?? this.recipeSettings,
      homePageSettings: homePageSettings ?? this.homePageSettings,
      layout: layout ?? this.layout,
      informationalTabs: informationalTabs ?? this.informationalTabs,
      scrollingSections: scrollingSections ?? this.scrollingSections,
      bottomModalAds: bottomModalAds ?? this.bottomModalAds,
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      if (banners != null) 'banners': banners!.map((x) => x.toMap()).toList(),
      if (categories != null)
        'categories': categories!.map((x) => x.toMap()).toList(),
      if (priceCategories != null)
        'price_categories': priceCategories!.map((x) => x.toMap()).toList(),
      if (popularProducts != null)
        'popularProducts': popularProducts!.map((x) => x.toMap()).toList(),
      if (ads != null) 'ads': ads!.map((x) => x.toMap()).toList(),
      if (pushAds != null) 'push_ads': pushAds!.map((x) => x.toMap()).toList(),
      if (ribbonBanners != null)
        'ribbon_banners': ribbonBanners!.map((x) => x.toMap()).toList(),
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
      if (recipeSettings != null) 'recipe_settings': recipeSettings!.toMap(),
      if (homePageSettings != null) 'home_page_settings': homePageSettings,
      if (layout != null) 'layout': layout?.map((x) => x.toMap()).toList(),
      if (informationalTabs != null)
        'informational_tabs': informationalTabs?.map((x) => x.id).toList(), 
      if (scrollingSections != null)
        'scrolling_sections': scrollingSections!.map((x) => x.toMap()).toList(),
      if (bottomModalAds != null)
        'bottom_modal_ads': bottomModalAds!.map((x) => x.toMap()).toList(),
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
      priceCategories: map['price_categories'] != null
          ? List<PriceCategory>.from(
              (map['price_categories'] as List<dynamic>).map<PriceCategory>(
                (x) => PriceCategory.fromMap(x as Map<String, dynamic>),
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
      ribbonBanners: map['ribbon_banners'] != null
          ? List<RibbonBanner>.from(
              (map['ribbon_banners'] as List<dynamic>).map<RibbonBanner>(
                (x) => RibbonBanner.fromMap(x as Map<String, dynamic>),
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
      recipeSettings: map['recipe_settings'] != null
          ? RecipeSettings.fromMap(
              map['recipe_settings'] as Map<String, dynamic>)
          : null,
      homePageSettings: map['home_page_settings'] is Map<String, dynamic>
          ? map['home_page_settings'] as Map<String, dynamic>
          : null,
      layout: map['layout'] != null
          ? List<DashboardSection>.from(
              (map['layout'] as List<dynamic>).map<DashboardSection>(
                (x) => DashboardSection.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      informationalTabs: map['informational_tabs'] != null
          ? List<InformationalTab>.from(
              (map['informational_tabs'] as List<dynamic>).map<InformationalTab>(
                (x) => InformationalTab.fromJson(x as Map<String, dynamic>),
              ),
            )
          : null,
      scrollingSections: map['scrolling_sections'] != null
          ? List<ScrollingSection>.from(
              (map['scrolling_sections'] as List<dynamic>).map<ScrollingSection>(
                (x) => ScrollingSection.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
      bottomModalAds: map['bottom_modal_ads'] != null
          ? List<BottomModalAd>.from(
              (map['bottom_modal_ads'] as List<dynamic>).map<BottomModalAd>(
                (x) => BottomModalAd.fromMap(x as Map<String, dynamic>),
              ),
            )
          : null,
    );
  }

  String toJson() => json.encode(toMap());

  factory Dashboard.fromJson(String source) =>
      Dashboard.fromMap(json.decode(source) as Map<String, dynamic>);

  static List<DashboardSection> getDefaultLayout() {
    return [
      DashboardSection(type: 'ads'),
      DashboardSection(type: 'push_ads'),
      DashboardSection(type: 'banners'),
      DashboardSection(type: 'flash_sales'),
      DashboardSection(type: 'categories'),
      DashboardSection(type: 'price_categories'),
      DashboardSection(type: 'special_categories'),
      DashboardSection(type: 'stories'),
      DashboardSection(type: 'scrolling_sections'),
      DashboardSection(type: 'cities_we_serve'),
      DashboardSection(type: 'blogs'),
      DashboardSection(type: 'bottom_modal_ads'),
    ];
  }
}


class CityStatus {
  final String name;
  final String? image;
  final bool hasActiveEnquiry;

  CityStatus({
    required this.name,
    this.image,
    required this.hasActiveEnquiry,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'name': name,
      if (image != null) 'image': image,
      'has_active_enquiry': hasActiveEnquiry,
    };
  }

  factory CityStatus.fromMap(Map<String, dynamic> map) {
    return CityStatus(
      name: map['name'] as String,
      image: map['image'] as String?,
      hasActiveEnquiry: map['has_active_enquiry'] as bool,
    );
  }
}

class Banner {
  final int id;
  final String? title;
  final String thumbnail;
  final bool isClickable;
  final String clickType; // 'products' or 'page'
  final String? targetPage;
  final int? targetPageId;
  final List<int> variantIds;
  final List<int> productIds;

  Banner({
    required this.id,
    required this.title,
    required this.thumbnail,
    this.isClickable = true,
    this.clickType = 'products',
    this.targetPage,
    this.targetPageId,
    this.variantIds = const [],
    this.productIds = const [],
  });

  Banner copyWith({
    int? id,
    String? title,
    String? thumbnail,
    bool? isClickable,
    String? clickType,
    String? targetPage,
    int? targetPageId,
    List<int>? variantIds,
    List<int>? productIds,
  }) {
    return Banner(
      id: id ?? this.id,
      title: title ?? this.title,
      thumbnail: thumbnail ?? this.thumbnail,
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
      'title': title,
      'thumbnail': thumbnail,
      'is_clickable': isClickable,
      'click_type': clickType,
      'target_page': targetPage,
      'target_page_id': targetPageId,
      'variant_ids': variantIds,
      'product_ids': productIds,
    };
  }

  factory Banner.fromMap(Map<String, dynamic> map) {
    return Banner(
      id: map['id'].toInt() as int,
      title: map['title'] ?? '',
      thumbnail: map['thumbnail'] as String,
      isClickable: map['is_clickable'] == true || map['is_clickable'] == 1,
      clickType: map['click_type'] ?? 'products',
      targetPage: map['target_page'],
      targetPageId: map['target_page_id']?.toInt(),
      variantIds: (map['variant_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
      productIds: (map['product_ids'] as List<dynamic>?)
              ?.map((e) => (e as num).toInt())
              .toList() ??
          [],
    );
  }

  String toJson() => json.encode(toMap());

  factory Banner.fromJson(String source) =>
      Banner.fromMap(json.decode(source) as Map<String, dynamic>);

  @override
  String toString() =>
      'Banner(id: $id, title: $title, thumbnail: $thumbnail, isClickable: $isClickable, clickType: $clickType)';

  @override
  bool operator ==(covariant Banner other) {
    if (identical(this, other)) return true;

    return other.id == id &&
        other.title == title &&
        other.thumbnail == thumbnail &&
        other.isClickable == isClickable &&
        other.clickType == clickType;
  }

  @override
  int get hashCode =>
      id.hashCode ^
      title.hashCode ^
      thumbnail.hashCode ^
      isClickable.hashCode ^
      clickType.hashCode;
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

class RecipeSettings {
  final String iconUrl;
  final bool isEnabled;
  final List<int> categoryIds;

  RecipeSettings({
    required this.iconUrl,
    required this.isEnabled,
    required this.categoryIds,
  });

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'icon_url': iconUrl,
      'is_enabled': isEnabled,
      'category_ids': categoryIds,
    };
  }

  factory RecipeSettings.fromMap(Map<String, dynamic> map) {
    return RecipeSettings(
      iconUrl: map['icon_url']?.toString() ?? '',
      isEnabled: map['is_enabled'] == true || map['is_enabled'] == 1,
      categoryIds: map['category_ids'] != null
          ? (map['category_ids'] as List)
              .map((e) => e is int ? e : int.tryParse(e.toString()) ?? 0)
              .toList()
          : [],
    );
  }
}
