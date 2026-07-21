class AppConstants {
  // ==========================================
  // ENVIRONMENT CONFIGURATION
  // ==========================================
  // Choose the appropriate base URL for your environment:

  // STAGING (Hostinger) - Use this for testing with hosted backend
  static const String baseUrl = 'https://staging-retail.fishmongers.biz/api/v1';

  // LOCAL DEVELOPMENT - Uncomment one of these for local testing:
  // static const String baseUrl = 'http://10.0.2.2:8000/api/v1'; // Android Emulator
  // static const String baseUrl = 'http://192.168.1.100:8000/api/v1'; // Physical Device (replace with your IP)
  // static const String baseUrl = 'http://localhost:8000/api/v1'; // iOS Simulator

  // PRODUCTION - Use this when deploying to production
  // static const String baseUrl = 'https://api.yourdomain.com/api/v1';

  // Updated endpoints to match Laravel API routes
  static const String settings = '$baseUrl/master';
  static const String loginUrl = '$baseUrl/auth/login';
  static const String registrationUrl = '$baseUrl/auth/register';
  static const String sendOTP = '$baseUrl/auth/forgot-password/send-otp';
  static const String verifyOtp = '$baseUrl/auth/forgot-password/verify-otp';
  static const String sendLoginOtp = '$baseUrl/auth/send-login-otp';
  static const String loginWithOtp = '$baseUrl/auth/login-with-otp';
  static const String verifyFirebaseLogin =
      '$baseUrl/auth/verify-firebase-login'; // Firebase OTP
  static const String checkPhoneRegistration =
      '$baseUrl/auth/check-phone'; // Check if phone is registered
  static const String sendRegisterOtp = '$baseUrl/auth/send-register-otp';
  static const String verifyRegisterOtp = '$baseUrl/auth/verify-register-otp';
  static const String resetPassword = '$baseUrl/auth/forgot-password/reset';
  static const String updateDeviceToken = '$baseUrl/auth/device-token';
  static const String changePassword = '$baseUrl/user/change-password';
  static const String updateProfile = '$baseUrl/user/update';
  static const String deleteAccount = '$baseUrl/user/delete-account';
  static const String getDashboardData = '$baseUrl/home';

  // Separated Dashboard Endpoints (for parallel loading)
  static const String getHomeBanners = '$baseUrl/home/banners';
  static const String getHomeCategories = '$baseUrl/home/categories';
  static const String getHomePopularProducts = '$baseUrl/home/popular-products';
  static const String getHomeAds = '$baseUrl/home/ads';
  static const String getHomeRibbonBanner = '$baseUrl/home/ribbon-banner';
  static const String getHomeFlashSales = '$baseUrl/home/flash-sales';
  static const String getHomeSpecialCategories =
      '$baseUrl/home/special-categories';
  static const String getHomeStorySections = '$baseUrl/home/story-sections';
  static const String getHomeDeliveryInfo = '$baseUrl/home/delivery-info';
  static const String getDeliveryWindows = '$baseUrl/delivery-windows';

  static const String getCategories = '$baseUrl/categories';
  static const String getSubCategories =
      '$baseUrl/categories'; // Use with query param
  static const String getShops = '$baseUrl/shops';
  static const String getShopDetails = '$baseUrl/shops'; // Append /{slug}
  static const String getProducts = '$baseUrl/products';
  static const String getVariants = '$baseUrl/variants';

  // Product Variant Endpoints (Primary Entity)
  static const String getProductVariants = '$baseUrl/product-variants';
  static const String getProductVariantDetails =
      '$baseUrl/product-variants/show';
  static const String productVariantFavoriteAddRemoveUrl =
      '$baseUrl/product-variants/favorite';
  static const String getFavoriteProductVariants =
      '$baseUrl/product-variants/favorites';
  static const String addProductVariantReview =
      '$baseUrl/product-variants/review';
  static const String getProductVariantReviews =
      '$baseUrl/product-variants/reviews';

  static const String getShopCategories =
      '$baseUrl/categories'; // Use with shop filter
  static const String getReviews = '$baseUrl/reviews';
  static const String getCategoryWiseProducts =
      '$baseUrl/product-variants'; // Use with category filter - NOW RETURNS VARIANTS
  static const String getProductDetails = '$baseUrl/product-variants/show';
  static const String getProductVariantsByParent = '$baseUrl/products/variants';
  static const String productFavoriteAddRemoveUrl =
      '$baseUrl/product-variants/favorite';
  static const String getFavoriteProducts =
      '$baseUrl/product-variants/favorites';
  static const String addAddress = '$baseUrl/addresses';
  static const String address = '$baseUrl/addresses';
  static const String getAddress = '$baseUrl/addresses';
  static const String addToCart = '$baseUrl/cart/add';
  static const String incrementQty = '$baseUrl/cart/update';
  static const String decrementQty = '$baseUrl/cart/update';
  static const String removeFromCart = '$baseUrl/cart';
  static const String getAllCarts = '$baseUrl/cart';
  static const String clearCart = '$baseUrl/cart/clear';
  static const String getAllGifts =
      '$baseUrl/gifts'; // TODO: Add to Laravel API
  static const String addGift = '$baseUrl/gifts'; // TODO: Add to Laravel API
  static const String updateGift = '$baseUrl/gifts'; // TODO: Add to Laravel API
  static const String removeGift = '$baseUrl/gifts'; // TODO: Add to Laravel API
  static const String buyNow = '$baseUrl/buy-now'; // TODO: Add to Laravel API
  static const String cartSummery = '$baseUrl/cart/checkout';
  static const String placeOrder = '$baseUrl/orders';
  static const String placeOrderV1 = '$baseUrl/orders';
  static const String orderAgain = '$baseUrl/orders/re-order';
  static const String buyNowOrderPlace =
      '$baseUrl/orders'; // TODO: Add to Laravel API
  static const String getOrders = '$baseUrl/orders';
  static const String getOrderDetails = '$baseUrl/orders/show';
  static const String cancelOrder = '$baseUrl/orders/cancel';
  static const String updateOrderContact = '$baseUrl/orders/update-contact';
  static const String addProductReview = '$baseUrl/product-variants/review';
  static const String getVoucher = '$baseUrl/vouchers';
  static const String collectVoucher = '$baseUrl/vouchers/collect';
  static const String applyVoucher = '$baseUrl/vouchers/apply';
  static const String ordePayment =
      '$baseUrl/orders'; // Append /{order}/payment
  static const String blogs = '$baseUrl/blogs'; // TODO: Add to Laravel API
  static const String blogDetails =
      '$baseUrl/blogs'; // TODO: Add to Laravel API

  static const String privacyPolicy = '$baseUrl/pages/privacy-policy';
  static const String termsAndConditions =
      '$baseUrl/pages/terms-and-conditions';
  static const String refundPolicy = '$baseUrl/pages/return-and-refund-policy';
  static const String cartPolicies = '$baseUrl/pages/cart-policies';
  static const String sellerInformation = '$baseUrl/pages/seller-information';
  static const String support = '$baseUrl/support';
  static const String contactUs = '$baseUrl/contact-us';
  static const String profileinfo = '$baseUrl/user';

  static const String logout = '$baseUrl/auth/logout';
  static const String flashSales = '$baseUrl/flash-sales';
  static const String flashSaleDetails =
      '$baseUrl/flash-sales'; // Append /{flashSale}
  static const String allCountry = '$baseUrl/countries';
  static const String storeMessage = '$baseUrl/chat/store-message';
  static const String getMessage = '$baseUrl/chat/messages';
  static const String sendMessage = '$baseUrl/chat/messages';
  static const String getShopsList = '$baseUrl/chat/shops';
  static const String unreadMessage =
      '$baseUrl/chat/unread-messages'; // TODO: Add to Laravel API

  // Search
  static const String searchSuggestions = '$baseUrl/search/suggestions';
  static const String search = '$baseUrl/search';
  static const String searchCategoryVariants =
      '$baseUrl/search/category-variants';
  static const String trackSearch = '$baseUrl/search/track';
  static const String clearSearchHistory = '$baseUrl/search/history';

  // Bulk Enquiries
  static String getBulkVariantsUrl(String city) =>
      '$baseUrl/bulk-enquiries/$city/variants';
  static const String sendBulkOtp = '$baseUrl/bulk-enquiries/send-otp';
  static const String verifyBulkOtp = '$baseUrl/bulk-enquiries/verify-otp';
  static const String submitBulkOrder = '$baseUrl/bulk-orders/submit';

  // Stock Notifications
  static const String stockNotificationSubscribe =
      '$baseUrl/stock-notifications/subscribe';
  static const String stockNotificationUnsubscribe =
      '$baseUrl/stock-notifications/unsubscribe';
  static const String stockNotificationCheck =
      '$baseUrl/stock-notifications/check';
  static const String stockNotificationMySubscriptions =
      '$baseUrl/stock-notifications/my-subscriptions';

  // Wallet
  static const String getWalletDetails = '$baseUrl/wallet';
  static const String getWalletBalance = '$baseUrl/wallet/balance';

  // Referral
  static const String getReferralStatus = '$baseUrl/referral';
  static const String claimReferralCode = '$baseUrl/referral/claim';

  // dynamic url based on the service name
  static String getDashboardInfoUrl(String serviceName) =>
      '$baseUrl/api/$serviceName/store/dashoard';

  // hive constants

  // Box Names
  static const String appSettingsBox = 'appSettings';
  static const String authBox = 'laundrySeller_authBox';
  static const String userBox = 'laundrySeller_userBox';
  static const String cartModelBox = 'hive_cart_model_box';
  static const String bulkCartBox = 'hive_bulk_cart_box';

  // Settings Veriable Names
  static const String firstOpen = 'firstOpen';
  static const String appLocal = 'appLocal';
  static const String isDarkTheme = 'isDarkTheme';
  static const String primaryColor = 'primaryColor';
  static const String appLogo = 'appLogo';
  static const String appName = 'appName';
  static const String splashLogo = 'splashLogo';

  // Auth Variable Names
  static const String authToken = 'token';

  // User Variable Names
  static const String userData = 'userData';
  static const String storeData = 'storeData';
  static const String cartData = 'cartData';
  static const String defaultAddress = 'defaultAddress';

  static String appCurrency = "₹";
  static String appServiceName = 'ecommerce';

  // ==========================================
  // PUSHER CONFIGURATION (WebSocket)
  // ==========================================
  // Replace these with your actual Pusher credentials from .env
  static String pusherApiKey =
      'your-pusher-key-here'; // Match PUSHER_APP_KEY from staging .env
  static String pusherCluster =
      'mt1'; // Match PUSHER_APP_CLUSTER from staging .env
}

enum FileSystem {
  file,
  image,
}
