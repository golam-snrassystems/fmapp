import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/category/category.dart';
import 'package:fishmongers/models/eCommerce/order/order_now_cart_model.dart';
import 'package:fishmongers/models/eCommerce/shop_message_model/shop.dart';
import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/models/eCommerce/ad/featured_ad.dart';
import 'package:fishmongers/views/eCommerce/home/layouts/story_variants_layout.dart';
import 'package:fishmongers/views/eCommerce/home/layouts/ad_variants_layout.dart';
import 'package:fishmongers/views/common/authentication/change_password_view.dart';
import 'package:fishmongers/views/common/authentication/confirm_otp_view.dart';
import 'package:fishmongers/views/common/authentication/create_new_password_view.dart';
import 'package:fishmongers/views/common/authentication/layouts/confirm_otp_layout.dart';
import 'package:fishmongers/views/common/authentication/login_view.dart';
import 'package:fishmongers/views/common/authentication/recover_password_view.dart';
import 'package:fishmongers/views/common/authentication/sign_up_view.dart';
import 'package:fishmongers/views/common/blog/blog_details_view.dart';
import 'package:fishmongers/views/common/blog/blogs_view.dart';
import 'package:fishmongers/views/common/language/language_view.dart';
import 'package:fishmongers/views/common/onboarding/onboarding_view.dart';
import 'package:fishmongers/views/common/other/privacy_policy_view.dart';
import 'package:fishmongers/views/common/other/available_coupons_view.dart';
import 'package:fishmongers/views/eCommerce/referral/referral_view.dart';
import 'package:fishmongers/views/common/other/refund_policy_view.dart';
import 'package:fishmongers/views/common/other/seller_information_view.dart';
import 'package:fishmongers/views/common/other/terms_confitions_view.dart';
import 'package:fishmongers/views/common/splash/splash_view.dart';
import 'package:fishmongers/views/common/support/supports_view.dart';
import 'package:fishmongers/views/eCommerce/address/add_update_address_view.dart';
import 'package:fishmongers/views/eCommerce/categories/categories_view.dart';
import 'package:fishmongers/views/eCommerce/checkout/checkout_view.dart';
import 'package:fishmongers/views/eCommerce/checkout/layouts/web_payment_page.dart';
import 'package:fishmongers/views/eCommerce/dashboard/dashboard_view.dart';
import 'package:fishmongers/views/eCommerce/favourites/favourites_products_view.dart';
import 'package:fishmongers/views/eCommerce/home/home_view.dart';
import 'package:fishmongers/views/eCommerce/home/layouts/flash_sale_details_layout.dart';
import 'package:fishmongers/views/eCommerce/manage_address/manage_address_view.dart';
import 'package:fishmongers/views/eCommerce/my_cart/my_cart_view.dart';
import 'package:fishmongers/views/eCommerce/my_message/my_chat_view.dart';
import 'package:fishmongers/views/eCommerce/my_message/my_message_view.dart';
import 'package:fishmongers/views/eCommerce/my_order/my_order_view.dart';
import 'package:fishmongers/views/eCommerce/notification/notification_view.dart';
import 'package:fishmongers/views/eCommerce/order_details/order_details_view.dart';
import 'package:fishmongers/views/eCommerce/order_now/order_now_view.dart';
import 'package:fishmongers/views/eCommerce/products/product_details_view.dart';
import 'package:fishmongers/views/eCommerce/products/products_view.dart';
import 'package:fishmongers/views/eCommerce/products/parent_product_view.dart';
import 'package:fishmongers/views/eCommerce/products/custom_collection_view.dart';
import 'package:fishmongers/views/eCommerce/profile/profile_view.dart';
import 'package:fishmongers/views/eCommerce/shops/shop_view.dart';
import 'package:fishmongers/views/eCommerce/shops/shops_view.dart';
import 'package:fishmongers/views/food/dashboard/dashboard_view.dart';
import 'package:fishmongers/views/food/home/home_view.dart';
import 'package:fishmongers/views/grocery/dashboard/dashboard_view.dart';
import 'package:fishmongers/views/grocery/home/home_view.dart';
import 'package:fishmongers/views/pharmacy/dashboard/dashboard_view.dart';
import 'package:fishmongers/views/pharmacy/home/home_view.dart';
import 'package:fishmongers/views/eCommerce/products/variant_selection_with_scroll_view.dart';
import 'package:fishmongers/views/eCommerce/special_category/special_category_view_all.dart';
import 'package:fishmongers/models/eCommerce/dashboard/special_category.dart';
import 'package:fishmongers/views/eCommerce/wallet/wallet_view.dart';
import 'package:fishmongers/views/eCommerce/recipes/recipes_view.dart';
import 'package:fishmongers/views/eCommerce/price_category/price_categories_products_view.dart';
import 'package:fishmongers/views/eCommerce/order_details/delivery_tracking_view.dart';
import 'package:fishmongers/models/eCommerce/order/order_model.dart';

import 'package:fishmongers/models/eCommerce/category/price_category.dart' as pc;

import 'views/common/currency/currency_view.dart';

class Routes {
  Routes._();

  // common routes name
  static const String splash = '/';
  static const String onbarding = '/onboarding';
  static const String login = '/login';
  static const String singUp = '/singUp';
  static const String confirmOTP = '/confirmOTP';
  static const String recoverPassword = '/recoverPassword';
  static const String createPassword = '/createPassword';
  static const String changePassword = '/changePassword';
  static const String webPaymentScreen = '/webPayementScreen';
  static const String supportView = '/supportView';
  static const String refundPolicyView = '/refundPolicyView';
  static const String termsAndConditionsView = '/termsAndConditionsView';
  static const String privacyPolicyView = '/privacyPolicyView';
  static const String sellerInformationView = '/sellerInformationView';
  static const String availableCouponsView = '/availableCouponsView';
  static const String referralView = '/referralView';
  static const String languageView = '/languageView';
  static const String bogs = '/bogs';
  static const String blogDetails = '/blogDetails';
  static const String currencyView = '/currencyView';

  // dynamic routes name
  static const String core = '/core';
  static const String homeView = '/homeView';
  static const String categoriesView = '/categoriesView';
  static const String productsView = '/productsView';
  static const String productDetailsView = '/productDetailsView';
  static const String parentProductView = '/parentProductView';
  static const String customCollectionView = '/customCollectionView';
  static const String shopView = '/shopView';
  static const String shopsView = '/shopsView';
  static const String shopProductsView = '/shopProductsView';
  static const String myCartView = '/myCartView';
  static const String checkoutView = '/checkoutView';
  static const String addUpdateAddressView = '/addUpdateAddressView';
  static const String profileView = '/profileView';
  static const String myOrderView = '/myOrderView';
  static const String myMessageView = '/myMessageView';
  static const String myChatView = '/myChatView';
  static const String orderDetailsView = '/orderDetailsView';
  static const String manageAddressView = '/manageAddressView';
  static const String favouritesProductView = '/favouritesProductView';
  static const String orderNowView = '/orderNowView';
  static const String notificationView = '/notificationView';
  static const String walletView = '/walletView';
  static const String flashSaleDetails = '/flashSaleDetails';
  static const String storyVariants = '/storyVariants'; // Added
  static const String variantSelectionWithScroll =
      '/variantSelectionWithScroll'; // Auto-scroll to selected variant
  static const String specialCategoryViewAll =
      '/specialCategoryViewAll'; // View all special category items
  static const String recipesView = '/recipesView';
  static const String priceCategoriesProductsView = '/priceCategoriesProductsView';
  static const String deliveryTrackingView = '/deliveryTrackingView';


  static String getCoreRouteName(String service) {
    return '$service$core';
  }

  static String getHomeViewRouteName(String service) {
    return '$service$homeView';
  }

  static String getStoryVariantsRouteName(String service) {
    return '$service$storyVariants';
  }

  static String getAdVariantsRouteName(String service) {
    return '$service/ad-variants';
  }

  static String getCategoriesViewRouteName(String service) {
    return '$service$categoriesView';
  }

  static String getProductsViewRouteName(String service) {
    return '$service$productsView';
  }

  static String getProductDetailsRouteName(String service) {
    return '$service$productDetailsView';
  }

  static String getParentProductViewRouteName(String service) {
    return '$service$parentProductView';
  }

  static String getCustomCollectionViewRouteName(String service) {
    return '$service$customCollectionView';
  }

  static String getShopViewRouteName(String service) {
    return '$service$shopView';
  }

  static String getShopsViewRouteName(String service) {
    return '$service$shopsView';
  }

  static String getShopProductsViewRouteName(String service) {
    return '$service$shopProductsView';
  }

  static String getMyCartViewRouteName(String service) {
    return '$service$myCartView';
  }

  static String getCheckoutViewRouteName(String service) {
    return '$service$checkoutView';
  }

  static String getAddUpdateAddressViewRouteName(String service) {
    return '$service$addUpdateAddressView';
  }

  static String getProfileViewRouteName(String service) {
    return '$service$profileView';
  }

  static String getMyOrderViewRouteName(String service) {
    return '$service$myOrderView';
  }

  static String getMyMessageViewRouteName(String service) {
    return '$service$myMessageView';
  }

  static String getChatViewRouteName(String service) {
    return '$service$myChatView';
  }

  static String getOrderDetailsViewRouteName(String service) {
    return '$service$orderDetailsView';
  }

  static String getManageAddressViewRouteName(String service) {
    return '$service$manageAddressView';
  }

  static String getFavouritesProductsViewRouteName(String service) {
    return '$service$favouritesProductView';
  }

  static String getOrderNowViewRouteName(String service) {
    return '$service$orderNowView';
  }

  static String getNotificationRouteName(String service) {
    return '$service$notificationView';
  }

  static String getWalletViewRouteName(String service) {
    return '$service$walletView';
  }

  static String getVariantSelectionWithScrollRouteName(String service) {
    return '$service$variantSelectionWithScroll';
  }

  static String getSpecialCategoryViewAllRouteName(String service) {
    return '$service$specialCategoryViewAll';
  }

  static String getRecipesViewRouteName(String service) {
    return '$service$recipesView';
  }

  static String getPriceCategoriesProductsViewRouteName(String service) {
    return '$service$priceCategoriesProductsView';
  }

  static String getDeliveryTrackingViewRouteName(String service) {
    return '$service$deliveryTrackingView';
  }
}


Widget getDashboardView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const EcommerceDashboardView();
    case 'food':
      return const FoodDashboardView();
    case 'grocery':
      return const GroceryDashboardView();
    case 'pharmacy':
      return const PharmacyDashboardView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getHomeView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const EcommerceHomeView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getCategoriesView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const EcommerceCategoriesView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getRecipesView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const RecipesView();
    default:
      return const Scaffold(
        body: Center(
          child: Text('Recipes not available for this service'),
        ),
      );
  }
}

Widget getProductsView(
  String serviceName,
  int? categoryId,
  String categoryName,
  String? sortType,
  int? subCategoryId,
  String? shopName,
  List<SubCategory> subCategories,
  List<int>? variantIds,
  List<int>? productIds,
) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceProductsView(
        categoryId: categoryId,
        categoryName: categoryName,
        sortType: sortType,
        subCategoryId: subCategoryId,
        shopName: shopName,
        subCategories: subCategories,
        variantIds: variantIds,
        productIds: productIds,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getProductDetailsView(String serviceName, int productId) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceProductDetailsView(
        productId: productId,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getParentProductView(String serviceName, int productId) {
  switch (serviceName) {
    case 'ecommerce':
      return ParentProductView(
        productId: productId,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getCustomCollectionView(
    String serviceName, String title, List<int>? variantIds, List<int>? productIds) {
  switch (serviceName) {
    case 'ecommerce':
      return CustomCollectionView(
        title: title,
        variantIds: variantIds,
        productIds: productIds,
      );
    default:
      return const Scaffold(body: Center(child: Text('Not available')));
  }
}

Widget getShopsView(String serviceName, {String? cityName}) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceShopsView(
        cityName: cityName,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getShopView(String serviceName, int shopId) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceShopView(
        shopId: shopId,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

// Widget getShopProductsView(String serviceName, int shopId, String shopName,
//     int categoryId, List<Category> categories) {
//   switch (serviceName) {
//     case 'ecommerce':
//       return EcommerceShopProductsView(
//         shopId: shopId,
//         shopName: shopName,
//         categoryId: categoryId,
//         categories: categories,
//       );
//     case 'food':
//       return const FoodHomeView();
//     case 'grocery':
//       return const GroceryHomeView();
//     case 'pharmacy':
//       return const PharmacyHomeView();
//     default:
//       throw Exception('Invalid service name: $serviceName');
//   }
// }

Widget getMyCartView(String serviceName, bool isRoot, bool isBuyNow) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceMyCartView(
        isRoot: isRoot,
        isBuyNow: isBuyNow,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getCheckoutView(
  String serviceName,
  double payableAmount,
  String? couponCode,
  bool? isBuyNow,
) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceCheckoutView(
        payableAmount: payableAmount,
        couponCode: couponCode,
        isBuyNow: isBuyNow ?? false,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getAddUpdateAddressView(String serviceName, AddAddress? address) {
  switch (serviceName) {
    case 'ecommerce':
      return AddUpdateAddressView(
        address: address,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getProfileView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const ProfileView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getMyOrderView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const MyOrderView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getMyMessageView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const MyMessageView();
    case 'food':
      return const MyMessageView();
    case 'grocery':
      return const MyMessageView();
    case 'pharmacy':
      return const MyMessageView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getMyChatView(String serviceName, Shop shop) {
  switch (serviceName) {
    case 'ecommerce':
      return MyChatView(
        shop: shop,
      );
    case 'food':
      return MyChatView(
        shop: shop,
      );
    case 'grocery':
      return MyChatView(
        shop: shop,
      );
    case 'pharmacy':
      return MyChatView(
        shop: shop,
      );
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getOrderDetailsView(String serviceName, int orderId) {
  switch (serviceName) {
    case 'ecommerce':
      return OrderDetailsView(
        orderId: orderId,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getManageAddressView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const ManageAddressView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getFavouritesProductsView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const FavouritesProductsView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getOrderNowView(
    String serviceName, OrderNowCartModel orderNowCartModel) {
  switch (serviceName) {
    case 'ecommerce':
      return EcommerceOrderNowView(
        orderNowCartModel: orderNowCartModel,
      );
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getNotificationView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const NotificationView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

Widget getWalletView(String serviceName) {
  switch (serviceName) {
    case 'ecommerce':
      return const WalletView();
    case 'food':
      return const FoodHomeView();
    case 'grocery':
      return const GroceryHomeView();
    case 'pharmacy':
      return const PharmacyHomeView();
    default:
      throw Exception('Invalid service name: $serviceName');
  }
}

String? getServiceName(RouteSettings settings) {
  if (settings.name != null) {
    List<String> parts = settings.name!.split('/');
    if (parts.length > 1) {
      return parts[0];
    }
  }
  return null;
}

Widget handleCommonRoutes(String? routeName, RouteSettings settings) {
  switch (routeName) {
    case Routes.splash:
      return const SplashView();
    case Routes.onbarding:
      return const OnboardingView();
    case Routes.login:
      return const LoginView();
    case Routes.singUp:
      return const SignUpView();
    case Routes.confirmOTP:
      final ConfirmOTPScreenArguments arguments =
          settings.arguments as ConfirmOTPScreenArguments;
      return ConfirmOTPView(
        arguments: arguments,
      );
    case Routes.recoverPassword:
      final bool isRecoverPassword = settings.arguments as bool;
      return RecoverPasswordView(
        isPasswordRecovery: isRecoverPassword,
      );
    case Routes.createPassword:
      final String forgotPasswordToken = settings.arguments as String;
      return CreateNewPasswordView(
        forgotPasswordToken: forgotPasswordToken,
      );
    case Routes.changePassword:
      return const ChangePasswordView();
    case Routes.webPaymentScreen:
      final WebPaymentScreenArg webPaymentScreenArg =
          settings.arguments as WebPaymentScreenArg;
      return WebPayementScreen(
        webPaymentScreenAr: webPaymentScreenArg,
      );
    case Routes.supportView:
      int? orderId;
      String? orderCode;
      if (settings.arguments != null) {
        if (settings.arguments is List) {
          final args = settings.arguments as List;
          orderId = args[0] as int;
          orderCode = args[1] as String;
        } else {
          orderId = settings.arguments as int;
        }
      }
      return SupportView(orderId: orderId, orderCode: orderCode);
    case Routes.termsAndConditionsView:
      return const TermsAndConditionsView();
    case Routes.refundPolicyView:
      return const RefundPolicyView();
    case Routes.privacyPolicyView:
      return const PrivacyPolicyView();
    case Routes.sellerInformationView:
      return const SellerInformationView();
    case Routes.availableCouponsView:
      return const AvailableCouponsView();
    case Routes.referralView:
      return const ReferralView();
    case Routes.languageView:
      return const LanguageView();
    case Routes.currencyView:
      return const CurrencyView();
    case Routes.flashSaleDetails:
      final List arguments = settings.arguments as List;
      return FlashSaleDetailsLayout(
        flashSaleId: arguments[0] as int,
        title: arguments[1] as String,
      );
    case Routes.bogs:
      return const BlogsView();
    case Routes.blogDetails:
      final int blogId = settings.arguments as int;
      return BlogDetailsView(blogId: blogId);

    default:
      throw Exception('Invalid route: $routeName');
  }
}

Route generatedRoutes(RouteSettings settings) {
  final String? serviceName = getServiceName(settings);

  if (serviceName != null &&
      settings.name == Routes.getCoreRouteName(serviceName)) {
    final Widget view = getDashboardView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getHomeViewRouteName(serviceName)) {
    final Widget view = getHomeView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getCategoriesViewRouteName(serviceName)) {
    final Widget view = getCategoriesView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getRecipesViewRouteName(serviceName)) {
    final Widget view = getRecipesView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getProductsViewRouteName(serviceName)) {
    final List arguments = settings.arguments as List;
    final int? categoryId = arguments[0];
    final String categoryName = arguments[1];
    final String? sortType = arguments[2];
    final int? subCategoryId = arguments[3];
    final String? shopName = arguments[4];
    final List<SubCategory> subCategories = arguments[5] as List<SubCategory>;
    final List<int>? variantIds =
        arguments.length > 6 ? arguments[6] as List<int>? : null;
    final List<int>? productIds =
        arguments.length > 7 ? arguments[7] as List<int>? : null;

    final Widget view = getProductsView(
        serviceName,
        categoryId,
        categoryName,
        sortType,
        subCategoryId,
        shopName,
        subCategories,
        variantIds,
        productIds);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getProductDetailsRouteName(serviceName)) {
    final int productId = settings.arguments as int;
    final Widget view = getProductDetailsView(serviceName, productId);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getParentProductViewRouteName(serviceName)) {
    final int productId = settings.arguments as int;
    final Widget view = getParentProductView(serviceName, productId);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getCustomCollectionViewRouteName(serviceName)) {
    final List arguments = settings.arguments as List;
    final String title = arguments[0] as String;
    final List<int>? variantIds = arguments[1] as List<int>?;
    final List<int>? productIds = arguments[2] as List<int>?;
    final Widget view = getCustomCollectionView(serviceName, title, variantIds, productIds);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getShopViewRouteName(serviceName)) {
    final shopId = settings.arguments as int;
    final Widget view = getShopView(serviceName, shopId);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getShopsViewRouteName(serviceName)) {
    final String? cityName =
        settings.arguments != null ? settings.arguments as String? : null;
    final Widget view = getShopsView(serviceName, cityName: cityName);
    return go(view, settings);
  }
  // else if (serviceName != null &&
  //     settings.name == Routes.getShopProductsViewRouteName(serviceName)) {
  //   final List arguments = settings.arguments as List;
  //   final int shopId = arguments[0];
  //   final int categoryId = arguments[1];
  //   final List<Category> categories = arguments[2];
  //   final String shopName = arguments[3];
  //   // final Widget view = getShopProductsView(
  //   //     serviceName, shopId, shopName, categoryId, categories);
  //   // return go(view, settings);
  // }
  else if (serviceName != null &&
      settings.name == Routes.getMyCartViewRouteName(serviceName)) {
    final List arg = settings.arguments as List;
    final bool isRoot = arg[0] as bool;
    final bool isBuyNow = arg[1] as bool;
    final Widget view = getMyCartView(serviceName, isRoot, isBuyNow);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getCheckoutViewRouteName(serviceName)) {
    final List arg = settings.arguments as List;

    final double payableAmount = arg[0];
    final String? couponCode = arg[1];
    final bool? isBuyNow = arg[2];
    final Widget view = getCheckoutView(
      serviceName,
      payableAmount,
      couponCode,
      isBuyNow,
    );
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getAddUpdateAddressViewRouteName(serviceName)) {
    final AddAddress? address = settings.arguments as AddAddress?;
    final Widget view = getAddUpdateAddressView(serviceName, address);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getProfileViewRouteName(serviceName)) {
    final Widget view = getProfileView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getMyOrderViewRouteName(serviceName)) {
    final Widget view = getMyOrderView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getMyMessageViewRouteName(serviceName)) {
    final Widget view = getMyMessageView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getChatViewRouteName(serviceName)) {
    final Shop shop = settings.arguments as Shop;
    final Widget view = getMyChatView(serviceName, shop);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getOrderDetailsViewRouteName(serviceName)) {
    final int orderId = settings.arguments as int;
    final Widget view = getOrderDetailsView(serviceName, orderId);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getDeliveryTrackingViewRouteName(serviceName)) {
    final order = settings.arguments as OrderModel;
    return go(DeliveryTrackingView(order: order), settings);
  } else if (serviceName != null &&

      settings.name == Routes.getManageAddressViewRouteName(serviceName)) {
    final Widget view = getManageAddressView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getFavouritesProductsViewRouteName(serviceName)) {
    final Widget view = getFavouritesProductsView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getOrderNowViewRouteName(serviceName)) {
    final OrderNowCartModel orderNowCartModel =
        settings.arguments as OrderNowCartModel;
    final Widget view = getOrderNowView(serviceName, orderNowCartModel);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getNotificationRouteName(serviceName)) {
    final Widget view = getNotificationView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getWalletViewRouteName(serviceName)) {
    final Widget view = getWalletView(serviceName);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getStoryVariantsRouteName(serviceName)) {
    final Story story = settings.arguments as Story;
    final Widget view = StoryVariantsLayout(story: story);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getAdVariantsRouteName(serviceName)) {
    final FeaturedAd ad = settings.arguments as FeaturedAd;
    final Widget view = AdVariantsLayout(ad: ad);
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name ==
          Routes.getVariantSelectionWithScrollRouteName(serviceName)) {
    final List arguments = settings.arguments as List;
    final int parentProductId = arguments[0] as int;
    final int? selectedVariantId = arguments[1] as int?;
    final Widget view = VariantSelectionWithScrollView(
      parentProductId: parentProductId,
      selectedVariantId: selectedVariantId,
    );
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name == Routes.getSpecialCategoryViewAllRouteName(serviceName)) {
    final SpecialCategory specialCategory =
        settings.arguments as SpecialCategory;
    final Widget view = SpecialCategoryViewAllView(
      specialCategory: specialCategory,
    );
    return go(view, settings);
  } else if (serviceName != null &&
      settings.name ==
          Routes.getPriceCategoriesProductsViewRouteName(serviceName)) {
    final pc.PriceCategory initialCategory =
        settings.arguments as pc.PriceCategory;
    final Widget view = PriceCategoriesProductsView(
      initialCategory: initialCategory,
    );
    return go(view, settings);
  } else {
    final Widget view = handleCommonRoutes(settings.name, settings);
    return go(view, settings);
  }
}

PageTransition<dynamic> go(Widget view, RouteSettings settings) {
  debugPrint("Route Name:  ${settings.name}");
  return PageTransition(
    child: view,
    type: PageTransitionType.theme,
    settings: settings,
    duration: const Duration(milliseconds: 300),
    reverseDuration: const Duration(milliseconds: 300),
  );
}
