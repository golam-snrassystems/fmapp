import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/models/eCommerce/cart/add_to_cart_model.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';
import 'package:fishmongers/models/eCommerce/cart/gift_add_model.dart';
import 'package:fishmongers/models/eCommerce/cart/gift_item.dart';
import 'package:fishmongers/services/eCommerce/cart_service/cart_service.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/eCommerce/product_variant_service/product_variant_service.dart';
import 'package:fishmongers/services/eCommerce/product_service/product_service.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart' as product_details;
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/utils/local_cart_helper.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';

class CartState {
  final bool isLoading;
  final List<CartItem> cartItems;
  CartState({
    required this.isLoading,
    required this.cartItems,
  });
}

class CartController extends StateNotifier<CartState> {
  final Ref ref;
  CartController(this.ref) : super(CartState(isLoading: false, cartItems: []));

  List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => _cartItems;

  List<ShopGift> _giftItems = [];
  List<ShopGift> get giftItems => _giftItems;

  Future<Map<String, double?>> _getCoordinates() async {
    final hiveService = ref.read(hiveServiceProvider);
    double? lat, lng;

    if (hiveService.userIsLoggedIn()) {
      final selectedAddress = await hiveService.getSelectedLocationAddress();
      if (selectedAddress != null && 
          selectedAddress.latitude != null && 
          selectedAddress.latitude!.isNotEmpty &&
          selectedAddress.longitude != null &&
          selectedAddress.longitude!.isNotEmpty) {
        lat = double.tryParse(selectedAddress.latitude!);
        lng = double.tryParse(selectedAddress.longitude!);
        debugPrint('📍 Using selected location: lat=$lat, lng=$lng');
      } else {
        // Try user default address
        final defaultAddress = await hiveService.getDefaultAddress();
        if (defaultAddress != null &&
            defaultAddress.latitude != null &&
            defaultAddress.latitude!.isNotEmpty &&
            defaultAddress.longitude != null &&
            defaultAddress.longitude!.isNotEmpty) {
          lat = double.tryParse(defaultAddress.latitude!);
          lng = double.tryParse(defaultAddress.longitude!);
          debugPrint('📍 Using default address: lat=$lat, lng=$lng');
        } else {
          debugPrint('⚠️ No coordinates found for logged-in user');
        }
      }
    } else {
      // Guest user
      final userBox = Hive.box(AppConstants.userBox);
      final guestLocation = userBox.get('guest_location');
      if (guestLocation != null) {
        lat = double.tryParse(guestLocation['latitude'].toString());
        lng = double.tryParse(guestLocation['longitude'].toString());
        debugPrint('📍 Using guest location: lat=$lat, lng=$lng');
      }
    }
    return {'lat': lat, 'lng': lng};
  }

  /// Auto-save current address if user has no saved addresses
  Future<void> _autoSaveAddressIfNeeded() async {
    try {
      final hiveService = ref.read(hiveServiceProvider);
      final addressController = ref.read(addressControllerProvider.notifier);
      
      // Get user's saved addresses
      await addressController.getAddress();
      final addresses = addressController.addressList;
      
      // Only proceed if user has no saved addresses
      if (addresses.isEmpty) {
        // Check if there's a selected location address
        final selectedAddress = await hiveService.getSelectedLocationAddress();
        
        if (selectedAddress != null) {
          // Get user info for name and phone
          final userInfo = await hiveService.getUserInfo();
          
          if (userInfo != null) {
            // Create address with user's name and phone
            final newAddress = AddAddress(
              name: userInfo.name ?? '',
              phone: userInfo.phone ?? '',
              area: selectedAddress.area,
              flatNo: selectedAddress.flatNo,
              postCode: selectedAddress.postCode,
              addressLine: selectedAddress.addressLine,
              addressLine2: selectedAddress.addressLine2,
              addressType: selectedAddress.addressType,
              latitude: selectedAddress.latitude,
              longitude: selectedAddress.longitude,
              isDefault: true, // Set as default since it's the first address
            );
            
            // Save the address
            final result = await addressController.addAddress(addAddress: newAddress);
            
            if (result.isSuccess) {
              // Refresh addresses list
              await addressController.getAddress();
              
              // Set as selected address
              final savedAddresses = addressController.addressList;
              if (savedAddresses.isNotEmpty) {
                await hiveService.saveDefaultDeliveryAddress(address: savedAddresses.first);
                await hiveService.saveSelectedLocationAddress(address: savedAddresses.first);
              }
              
              debugPrint('✅ Auto-saved current address as user\'s first saved address');
            }
          }
        }
      }
    } catch (error) {
      debugPrint('⚠️ Failed to auto-save address: $error');
      // Don't throw error - this is a background operation
    }
  }

  Future<void> addToCart({
    required AddToCartModel addToCartModel,
  }) async {
    state = CartState(isLoading: true, cartItems: cartItems);
    try {
      // Check if user is logged in
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Auto-save current address if no saved addresses exist
        await _autoSaveAddressIfNeeded();
        
        // Logged in: Use API
        final coords = await _getCoordinates(); // Get coordinates
        final response = await ref
            .read(cartServiceProvider)
            .addToCart(
              addToCartModel: addToCartModel,
              latitude: coords['lat'],
              longitude: coords['lng'],
            );

        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['data']['cart_items'];
          _cartItems =
              data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
          ref.read(shopIdsProvider.notifier).toogleAllShopId();
          GlobalFunction.showCustomSnackbar(
            message: response.data['message'],
            isSuccess: true,
          );
          
          // Check and remove items where cart quantity > product stock
          await _checkAndRemoveOverStockedItems();
        }
      } else {
        // Guest: Use local cart
        // Fetch product details to store in local cart
        final productDetails = await _getProductDetails(
          productId: addToCartModel.productId,
          variantId: addToCartModel.productVariantId,
        );

        // Fetch guest selected location to save with cart item
        final selectedAddress = await ref.read(hiveServiceProvider).getSelectedLocationAddress();
        if (selectedAddress != null) {
          productDetails['latitude'] = selectedAddress.latitude;
          productDetails['longitude'] = selectedAddress.longitude;
        }
        
        await LocalCartHelper.addToLocalCart(
          productId: addToCartModel.productVariantId!,  // Use variant ID as cart item ID
          productVariantId: addToCartModel.productVariantId,
          quantity: addToCartModel.quantity,
          productDetails: productDetails,
        );
        
        // Update cart items from local storage
        _cartItems = LocalCartHelper.getLocalCartItems();
        
        GlobalFunction.showCustomSnackbar(
          message: 'Added to cart',
          isSuccess: true,
        );
      }

      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      state = CartState(isLoading: false, cartItems: cartItems);
      debugPrint("Error Logs: ${error.toString()}");
      GlobalFunction.showCustomSnackbar(
        message: 'Failed to add to cart',
        isSuccess: false,
      );
    }
  }
  
  /// Get product details for local cart storage
  Future<Map<String, dynamic>> _getProductDetails({
    required int productId,
    required int? variantId,
  }) async {
    try {
      if (variantId == null) {
        throw Exception("Cannot add to cart: Product Variant ID is missing.");
      }

      // Fetch variant details directly using variant API
      debugPrint('🔍 Fetching variant details for Variant ID: $variantId');
      
      final variant = await ref.read(productVariantServiceProvider).getProductVariantDetails(variantId);
      
      debugPrint('✅ Found variant: ${variant.fullName}');
      debugPrint('🖼️ Thumbnail URL: ${variant.thumbnail}');
      debugPrint('📦 Stock: ${variant.stock}');
      
      // Format delivery window text
      String deliveryWindowText = '';
      if (variant.deliveryWindow != null) {
        deliveryWindowText = variant.deliveryWindow!.isTomorrow 
            ? 'Tomorrow ${variant.deliveryWindow!.timeRange}'
            : variant.deliveryWindow!.timeRange;
      }
      
      // Use the VARIANT's details directly
      return {
        'shop_id': variant.product.shop.id,
        'shop_name': variant.product.shop.name,
        'shop_logo': variant.product.shop.logo,
        'shop_rating': variant.product.shop.rating?.toString() ?? '0', 
        'delivery_window': deliveryWindowText,
        'shop_delivery_charge': variant.product.shop.deliveryCharge,
        'shop_delivery_charge_type': variant.product.shop.deliveryChargeType,
        'name': variant.fullName,  // Already formatted as "Product Name (Variant Name)"
        'thumbnail': variant.thumbnail,
        'brand': variant.product.brand ?? '',
        'price': variant.price,
        'discount_price': variant.discountPrice,
        'discount_percentage': variant.discountRate,
        'rating': variant.averageRating,
        'total_reviews': variant.reviewsCount.toString(),
        'total_sold': '0',
        'stock': variant.stock, 
        'unit': variant.unit, 
        'min_order_quantity': variant.minOrderQuantity,
      };
    } catch (e) {
      debugPrint('❌ Error fetching variant details: $e');
      rethrow;
    }
  }

  Future<void> increment({required int productId, int? productVariantId}) async {
    try {
      state = CartState(isLoading: true, cartItems: cartItems);
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Logged in: Use API
        final coords = await _getCoordinates();
        final response =
            await ref.read(cartServiceProvider).increentQty(
              productId: productId, 
              productVariantId: productVariantId,
              latitude: coords['lat'],
              longitude: coords['lng'],
            );
        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['data']['cart_items'];
          _cartItems =
              data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
          
          // Check and remove items where cart quantity > product stock
          await _checkAndRemoveOverStockedItems();
        }
      } else {
        // Guest: Use local cart
        // Note: For guest cart, productId is actually the variantId
        final success = await LocalCartHelper.incrementLocalCart(
          productId: productVariantId!,  // Use variant ID as cart item ID
          productVariantId: productVariantId,
        );
        
        if (success) {
          _cartItems = LocalCartHelper.getLocalCartItems();
        } else {
          GlobalFunction.showCustomSnackbar(
            message: 'Cannot add more items (stock limit reached)',
            isSuccess: false,
          );
        }
      }
      
      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      state = CartState(isLoading: false, cartItems: cartItems);
      debugPrint(error.toString());
    }
  }

  Future<void> decrement({required int productId, int? productVariantId}) async {
    try {
      state = CartState(isLoading: true, cartItems: cartItems);
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Check if item is at minimum quantity
        int? currentQuantity;
        int? minQuantity;
        for (var cartItem in _cartItems) {
          for (var product in cartItem.cartProduct) {
            if (product.id == productId && product.productVariantId == productVariantId) {
              currentQuantity = product.quantity;
              minQuantity = product.minOrderQuantity;
              break;
            }
          }
          if (currentQuantity != null) break;
        }
        
        // If at minimum quantity, remove from cart instead of decrementing
        if (currentQuantity != null && minQuantity != null && currentQuantity <= minQuantity) {
          await removeFromCart(productId: productId, productVariantId: productVariantId);
          return;
        }
        
        final coords = await _getCoordinates();
        final response = await ref
            .read(cartServiceProvider)
            .decrementQty(
              productId: productId,
              productVariantId: productVariantId,
              latitude: coords['lat'],
              longitude: coords['lng'],
            );
        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['data']['cart_items'];
          _cartItems =
              data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
        }
      } else {
        // Guest: Use local cart
        // Note: For guest cart, productId is actually the variantId
        final success = await LocalCartHelper.decrementLocalCart(
          productId: productVariantId!,  // Use variant ID as cart item ID
          productVariantId: productVariantId,
        );
        
        if (success) {
          _cartItems = LocalCartHelper.getLocalCartItems();
        } else {
          // At minimum quantity, remove from cart
          await removeFromCart(productId: productId, productVariantId: productVariantId);
          return;
        }
      }
      
      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      state = CartState(isLoading: false, cartItems: cartItems);

      debugPrint(error.toString());
    }
  }

  Future<void> removeFromCart({required int productId, int? productVariantId}) async {
    try {
      state = CartState(isLoading: true, cartItems: cartItems);
      
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Logged in: Use API
        final coords = await _getCoordinates();
        final response = await ref
            .read(cartServiceProvider)
            .removeFromCart(
              productId: productId,
              productVariantId: productVariantId,
              latitude: coords['lat'],
              longitude: coords['lng'],
            );
        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['data']['cart_items'];
          _cartItems =
              data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
          GlobalFunction.showCustomSnackbar(
            message: response.data['message'],
            isSuccess: true,
          );
        }
      } else {
        // Guest: Use local cart
        // Note: For guest cart, productId is actually the variantId
        await LocalCartHelper.removeFromLocalCart(
          productId: productVariantId!,  // Use variant ID as cart item ID
          productVariantId: productVariantId,
        );
        
        _cartItems = LocalCartHelper.getLocalCartItems();
        
        GlobalFunction.showCustomSnackbar(
          message: 'Removed from cart',
          isSuccess: true,
        );
      }
      
      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      state = CartState(isLoading: false, cartItems: cartItems);
      GlobalFunction.showCustomSnackbar(
        message: 'Failed to remove item from cart',
        isSuccess: false,
      );
      debugPrint(error.toString());
    }
  }

  Future<void> getAllCarts() async {
    try {
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Logged in: Use API
        final coords = await _getCoordinates();
        final response = await ref.read(cartServiceProvider).getAllCarts(
          latitude: coords['lat'],
          longitude: coords['lng'],
        );
        if (response.statusCode == 200) {
          final List<dynamic> data = response.data['data']['cart_items'];
          _cartItems =
              data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
          
          // Check and remove items where cart quantity > product stock
          await _checkAndRemoveOverStockedItems();
        }
      } else {
        // Guest: Load from local storage
        _cartItems = LocalCartHelper.getLocalCartItems();
        
        // Smart Refresh: Check for corrupted items or missing delivery info and re-fetch if needed
        bool needsUpdate = false;
        for (var shopCartIndex = 0; shopCartIndex < _cartItems.length; shopCartIndex++) {
          var shopCart = _cartItems[shopCartIndex];
          bool shopNeedsUpdate = false;
          String? updatedDeliveryWindow;
          double? updatedDeliveryCharge;
          String? updatedDeliveryChargeType;
          
          for (var i = 0; i < shopCart.cartProduct.length; i++) {
            var product = shopCart.cartProduct[i];
            
            // Detect corruption OR missing delivery window: 
            // Name contains 'Product' (case insensitive) or Price is 0 or Stock is 0
            // OR delivery window is missing
            bool isCorrupted = product.name.toLowerCase().contains('product') || 
                              product.price == 0 || 
                              product.productStock == 0;
            bool missingDeliveryInfo = shopCart.deliveryWindow == null || 
                                       shopCart.deliveryWindow!.isEmpty ||
                                       shopCart.deliveryCharge == null;
            
            if (isCorrupted || missingDeliveryInfo) {
              debugPrint('🛠️ Detected ${isCorrupted ? "corrupted" : "incomplete"} guest item: ${product.name} (ID: ${product.productVariantId}). Attempting repair...');
              
              try {
                final details = await _getProductDetails(
                  productId: product.id,
                  variantId: product.productVariantId,
                );
                
                if (isCorrupted) {
                  // Construct healthy CartProduct
                  final healthyProduct = CartProduct(
                     id: product.id,
                     productVariantId: product.productVariantId,
                     name: details['name'] ?? 'Restored Item', 
                     thumbnail: details['thumbnail'] ?? '',
                     brand: details['brand'],
                     price: (details['price'] as num).toDouble(),
                     discountPrice: (details['discount_price'] as num).toDouble(),
                     discountPercentage: (details['discount_percentage'] as num).toDouble(),
                     productStock: (details['stock'] as num).toInt(),
                     minOrderQuantity: (details['min_order_quantity'] as num).toInt(),
                     quantity: product.quantity, 
                     unit: details['unit'] ?? '', 
                     rating: (details['rating'] as num).toDouble(),
                     totalReviews: details['total_reviews'].toString(),
                     totalSold: details['total_sold'].toString(),
                     color: product.color,  
                     size: product.size,    
                     gift: product.gift,
                  );
                  
                  // Update quantity check in case stock is lower than current quantity
                  if (healthyProduct.quantity > healthyProduct.productStock) {
                      healthyProduct.quantity = healthyProduct.productStock;
                  }

                  // Update the product in the list
                  shopCart.cartProduct[i] = healthyProduct;
                  debugPrint('✅ Repaired item: ${healthyProduct.name} with price ${healthyProduct.price}');
                }
                
                // Update shop-level delivery info from the latest fetched details
                if (details['delivery_window'] != null) {
                  updatedDeliveryWindow = details['delivery_window'].toString();
                }
                if (details['shop_delivery_charge'] != null) {
                  updatedDeliveryCharge = (details['shop_delivery_charge'] as num).toDouble();
                }
                if (details['shop_delivery_charge_type'] != null) {
                  updatedDeliveryChargeType = details['shop_delivery_charge_type'].toString();
                }
                
                shopNeedsUpdate = true;
                
              } catch (e) {
                debugPrint('⚠️ Failed to repair guest item: $e');
              }
            }
          }
          
          // If any product in this shop was repaired or delivery info was updated, 
          // recreate the CartItem with updated shop-level fields
          if (shopNeedsUpdate) {
            final updatedCartItem = CartItem(
              shopId: shopCart.shopId,
              shopName: shopCart.shopName,
              shopLogo: shopCart.shopLogo,
              shopRating: shopCart.shopRating,
              cartProduct: shopCart.cartProduct,
              hasGift: shopCart.hasGift,
              latitude: shopCart.latitude,
              longitude: shopCart.longitude,
              deliveryRadiusKm: shopCart.deliveryRadiusKm,
              deliveryWindow: updatedDeliveryWindow ?? shopCart.deliveryWindow,
              deliveryCharge: updatedDeliveryCharge ?? shopCart.deliveryCharge,
              deliveryChargeType: updatedDeliveryChargeType ?? shopCart.deliveryChargeType,
            );
            
            _cartItems[shopCartIndex] = updatedCartItem;
            needsUpdate = true;
            debugPrint('✅ Updated shop ${shopCart.shopId} with delivery window: $updatedDeliveryWindow, charge: $updatedDeliveryCharge');
          }
        }
        
        if (needsUpdate) {
           debugPrint('✅ Guest cart repaired. Saving to Hive...');
           await LocalCartHelper.saveLocalCartItems(_cartItems);
           // Reload to ensure consistency
           _cartItems = LocalCartHelper.getLocalCartItems();
        }
      }
      
      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      state = CartState(isLoading: false, cartItems: cartItems);

      debugPrint(error.toString());
      rethrow;
    }
  }

  Future<void> clearLocalCart() async {
    try {
      // Check if user is logged in before calling API
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      
      if (isLoggedIn) {
        // Clear cart on backend for logged-in users
        await ref.read(cartServiceProvider).clearCart();
      } else {
        // Clear local storage for guest users
        await LocalCartHelper.clearLocalCart();
      }
      
      // Clear local state (for both logged-in and guest users)
      _cartItems = [];
      ref.read(shopIdsProvider.notifier).clearCalculation();
      state = CartState(isLoading: false, cartItems: []);
    } catch (error) {
      debugPrint('Error clearing cart: ${error.toString()}');
      // Still clear locally even if API fails
      await LocalCartHelper.clearLocalCart();
      _cartItems = [];
      ref.read(shopIdsProvider.notifier).clearCalculation();
      state = CartState(isLoading: false, cartItems: []);
    }
  }
  
  /// Sync local guest cart to server when user logs in
  Future<void> syncLocalCartToServer() async {
    try {
      // Get local cart items
      final localItems = LocalCartHelper.getLocalCartItems();
      
      debugPrint('🔄 Syncing local cart to server: ${localItems.length} shop carts found');
      
      // Get coordinates for cart operations
      final coords = await _getCoordinates();
      debugPrint('📍 Using coordinates: lat=${coords['lat']}, lng=${coords['lng']}');
      
      // CRITICAL: Always clear server cart first before syncing
      // This prevents old server cart items from being merged with new local cart
      debugPrint('🧹 Clearing any existing server cart before sync...');
      try {
        final response = await ref.read(cartServiceProvider).getAllCarts(
          latitude: coords['lat'],
          longitude: coords['lng'],
        );
        
        if (response.statusCode == 200) {
          final List<dynamic> serverItems = response.data['data']['cart_items'] ?? [];
          if (serverItems.isNotEmpty) {
            debugPrint('🗑️ Found ${serverItems.length} old server cart items to remove');
            for (var item in serverItems) {
              for (var product in item['cart_product'] ?? []) {
                try {
                  await ref.read(cartServiceProvider).removeFromCart(
                    productId: product['product_id'],
                    productVariantId: product['product_variant_id'],
                    latitude: coords['lat'],
                    longitude: coords['lng'],
                  );
                  debugPrint('✅ Removed old server item: ${product['product_name']}');
                } catch (e) {
                  debugPrint('⚠️ Failed to remove old item: $e');
                }
              }
            }
            debugPrint('✅ Server cart cleared successfully');
          } else {
            debugPrint('✅ Server cart was already empty');
          }
        }
      } catch (e) {
        debugPrint('⚠️ Error clearing server cart: $e');
      }
      
      // If local cart is empty, we're done (server is already cleared)
      if (localItems.isEmpty) {
        debugPrint('📦 Local cart is empty - sync complete');
        _cartItems = [];
        return;
      }
      
      // Now sync local cart items to the clean server cart
      int totalItems = 0;
      for (var item in localItems) {
        totalItems += item.cartProduct.length;
      }
      debugPrint('📊 Syncing $totalItems local products to clean server cart');
      
      // Sync each product to server
      for (var cartItem in localItems) {
        for (var product in cartItem.cartProduct) {
          try {
            // CRITICAL FIX: For guest carts, product.id is actually the variant ID
            // We need to fetch the actual product ID from the variant
            int actualProductId = product.id;
            
            // If we have a variant ID, fetch the variant to get the actual product ID
            if (product.productVariantId != null) {
              try {
                final variant = await ref.read(productVariantServiceProvider).getProductVariantDetails(product.productVariantId!);
                actualProductId = variant.product.id;
                debugPrint('📦 Variant ${product.productVariantId} belongs to product $actualProductId');
              } catch (e) {
                debugPrint('⚠️ Failed to fetch variant details, using fallback: $e');
                // Fallback: if variant fetch fails, the product.id might already be correct
              }
            }
            
            await ref.read(cartServiceProvider).addToCart(
              addToCartModel: AddToCartModel(
                productId: actualProductId,
                productVariantId: product.productVariantId,
                quantity: product.quantity,
              ),
              latitude: coords['lat'],
              longitude: coords['lng'],
            );
            debugPrint('✅ Synced product ${product.name}');
          } catch (e) {
            debugPrint('❌ Failed to sync product ${product.name}: $e');
          }
        }
      }
      
      // Clear local cart after sync
      await LocalCartHelper.clearLocalCart();
      debugPrint('🧹 Cleared local cart');
      
      // Fetch updated cart from server
      await getAllCarts();
      
      // Force state notification to ensure UI updates
      state = CartState(isLoading: false, cartItems: cartItems);
      debugPrint('🔔 Notified state listeners with ${_cartItems.length} cart items');
      
      // Initialize shop IDs for checkout button
      ref.read(shopIdsProvider.notifier).addAllShopIds();
      debugPrint('✅ Initialized ${ref.read(shopIdsProvider).length} shop IDs for checkout');
      
      debugPrint('✅ Cart sync complete!');
      
    } catch (error) {
      debugPrint('Error syncing local cart: ${error.toString()}');
    }
  }
  
  Future<void> _checkAndRemoveOverStockedItems() async {
    List<CartProduct> itemsToRemove = [];
    
    for (var cartItem in _cartItems) {
      for (var product in cartItem.cartProduct) {
        if (product.quantity > product.productStock) {
          itemsToRemove.add(product);
        }
      }
    }
    
    if (itemsToRemove.isNotEmpty) {
      for (var product in itemsToRemove) {
        await removeFromCart(
          productId: product.id,
          productVariantId: product.productVariantId,
        );
      }
      
      final message = itemsToRemove.length == 1
          ? 'An item in your cart exceeded available stock and has been removed'
          : '${itemsToRemove.length} items in your cart exceeded available stock and have been removed';
      
      GlobalFunction.showCustomSnackbar(
        message: message,
        isSuccess: false,
      );
    }
  }

  Future<void> getAllGifts({required int shopId}) async {
    state = CartState(isLoading: true, cartItems: cartItems);
    try {
      final response = await ref.read(cartServiceProvider).getAllGifts(
            shopId: shopId,
          );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data']['gifts'];
        _giftItems =
            data.map((giftItem) => ShopGift.fromMap(giftItem)).toList();
      }

      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      debugPrint(error.toString());
    } finally {
      state = CartState(isLoading: false, cartItems: cartItems);
    }
  }

  Future<void> addGiftToCart({required GiftAddModel giftAddModel}) async {
    state = CartState(isLoading: true, cartItems: cartItems);
    try {
      final response = await ref
          .read(cartServiceProvider)
          .addGiftToCart(giftAddModel: giftAddModel);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data']['cart_items'];
        _cartItems =
            data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
      }

      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error, stackTrace) {
      debugPrint(stackTrace.toString());
      debugPrint(error.toString());
    } finally {
      state = CartState(isLoading: false, cartItems: cartItems);
    }
  }

  Future<void> deleteGiftFromCart({required int giftId}) async {
    state = CartState(isLoading: true, cartItems: cartItems);
    try {
      final response = await ref
          .read(cartServiceProvider)
          .deleteGiftFromCart(giftId: giftId);
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data']['cart_items'];
        _cartItems =
            data.map((cartItem) => CartItem.fromJson(cartItem)).toList();
      }

      state = CartState(isLoading: false, cartItems: cartItems);
    } catch (error) {
      debugPrint(error.toString());
    } finally {
      state = CartState(isLoading: false, cartItems: cartItems);
    }
  }

  int? getCartItemQuantity({required int productId, int? productVariantId}) {
    for (var cartItem in _cartItems) {
      for (var product in cartItem.cartProduct) {
        // For logged-in: product.id = productId, product.productVariantId = variantId
        // For guest: product.id = variantId, product.productVariantId = variantId
        // Check both scenarios
        bool isMatch = false;
        if (productVariantId != null) {
          // If variant exists, match by variant ID (works for both logged-in and guest)
          isMatch = product.productVariantId == productVariantId;
        } else {
          // If no variant, match by product ID
          isMatch = product.id == productId;
        }
        
        if (isMatch) {
          return product.quantity;
        }
      }
    }
    return null;
  }
}

final cartController = StateNotifierProvider<CartController, CartState>(
    (ref) => CartController(ref));

// Alias for consistency with other providers
final cartControllerProvider = cartController;

class CartSummeryController extends StateNotifier<Map<String, dynamic>> {
  final Ref ref;
  CartSummeryController(this.ref)
      : super({
          "totalAmount": 0.0,
          "payableAmount": 0.0,
          "discount": 0.0,
          "deliveryCharge": 0.0,
          "applyCoupon": false,
          "giftCharge": 0.0,
          "orderTaxAmount": 0.0,
          "allVatTaxes": []
        });

  Future<void> calculateCartSummery({
    required String? couponCode,
    required List<int> shopIds,
    bool showSnackbar = false,
    int? isBuyNow,
  }) async {
    try {
      final isLoggedIn = ref.read(hiveServiceProvider).userIsLoggedIn();
      if (!isLoggedIn) {
        // Guest: Calculate locally from cart items with actual shop delivery charges
        final cartItems = ref.read(cartController).cartItems;
        double totalAmount = 0.0;
        double totalDeliveryCharge = 0.0;
        
        debugPrint('📦 Guest Cart Summary Calculation:');
        debugPrint('   Total shops in cart: ${cartItems.length}');
        debugPrint('   Selected shop IDs: $shopIds');
        
        for (var shopCart in cartItems) {
          // Check if this shop is selected for checkout (if shopIds list is used for filtering)
          if (shopIds.isEmpty || shopIds.contains(shopCart.shopId)) {
            debugPrint('   Shop ${shopCart.shopId} (${shopCart.shopName}):');
            debugPrint('      Delivery Charge: ${shopCart.deliveryCharge ?? "null"}');
            
            // Add shop's actual delivery charge
            if (shopCart.deliveryCharge != null && shopCart.deliveryCharge! > 0) {
              totalDeliveryCharge += shopCart.deliveryCharge!;
              debugPrint('      ✅ Added ${shopCart.deliveryCharge} to total');
            } else {
              debugPrint('      ⚠️ No delivery charge found - using fallback \$10');
              totalDeliveryCharge += 10.0; // Fallback to $10 if not set
            }
            
            for (var product in shopCart.cartProduct) {
              // Calculate price based on having discount or not
               double price = product.discountPrice > 0 ? product.discountPrice : product.price;
              totalAmount += (price * product.quantity);
            }
          }
        }
        
        debugPrint('💰 Final calculation:');
        debugPrint('   Subtotal: $totalAmount');
        debugPrint('   Total Delivery: $totalDeliveryCharge');
        
        // Calculate GST for guest users (on subtotal only, excluding delivery)
        double orderTaxAmount = 0.0;
        List<Map<String, dynamic>> allVatTaxes = [];
        
        final masterData = ref.read(masterControllerProvider.notifier).materModel.data;
        if (masterData.gstEnabled && masterData.gstPercentage > 0) {
          orderTaxAmount = (totalAmount * (masterData.gstPercentage / 100));
          allVatTaxes = [
            {
              'id': 1,
              'name': 'GST',
              'percentage': masterData.gstPercentage,
              'amount': orderTaxAmount,
            }
          ];
          debugPrint('   GST (${masterData.gstPercentage}%): $orderTaxAmount');
        }
        
        double payableAmount = totalAmount + totalDeliveryCharge + orderTaxAmount;
        debugPrint('   Payable: $payableAmount');
        
        state = {
          'totalAmount': totalAmount,
          'payableAmount': payableAmount,
          'discount': 0.0,
          'deliveryCharge': totalDeliveryCharge,
          'applyCoupon': false,
          'giftCharge': 0.0,
          'orderTaxAmount': orderTaxAmount,
          'allVatTaxes': allVatTaxes
        };
        return;
      }

      final response = await ref.read(cartServiceProvider).cartSummery(
            couponId: couponCode,
            shopIds: shopIds,
            isBuyNow: isBuyNow,
          );
      if (response.statusCode == 200) {
        state = {
          'totalAmount': response.data['data']['checkout']['total_amount'],
          'payableAmount': response.data['data']['checkout']['payable_amount'],
          'discount': response.data['data']['checkout']['coupon_discount'],
          'deliveryCharge': response.data['data']['checkout']
              ['delivery_charge'],
          'applyCoupon': response.data['data']['apply_coupon'],
          'giftCharge': response.data['data']['checkout']['gift_charge'],
          'orderTaxAmount': response.data['data']['checkout']
              ['order_tax_amount'],
          'allVatTaxes': response.data['data']['checkout']['all_vat_taxes']
        };
      }
      if (showSnackbar) {
        GlobalFunction.showCustomSnackbar(
          message: response.data['message'],
          isSuccess: response.data['data']['apply_coupon'],
        );
      }
    } catch (error) {
      debugPrint(error.toString());
    }
  }
}

final cartSummeryController =
    StateNotifierProvider<CartSummeryController, Map<String, dynamic>>(
        (ref) => CartSummeryController(ref));

class BuyNowSummeryController extends StateNotifier<Map<String, dynamic>> {
  final Ref ref;
  BuyNowSummeryController(this.ref)
      : super({
          "totalAmount": 0.0,
          "payableAmount": 0.0,
          "discount": 0.0,
          "deliveryCharge": 0.0,
          "applyCoupon": false,
          "giftCharge": 0.0,
          'orderTaxAmount': 0.0
        });

  Future<void> calculateCartSummery({
    required String? couponCode,
    required int productId,
    required int quantity,
    bool showSnackbar = false,
  }) async {
    try {
      final response = await ref.read(cartServiceProvider).buyNow(
            couponCode: couponCode,
            productId: productId,
            quantity: quantity,
          );
      if (response.statusCode == 200) {
        state = {
          'totalAmount': response.data['data']['total_amount'],
          'payableAmount': response.data['data']['total_payable_amount'],
          'discount': response.data['data']['coupon_discount'],
          'deliveryCharge': response.data['data']['delivery_charge'],
          'applyCoupon': response.data['data']['apply_coupon'],
          'giftCharge': response.data['data']['gift_charge'],
          'orderTaxAmount': response.data['data']['order_tax_amount'],
        };
      }
      if (showSnackbar) {
        GlobalFunction.showCustomSnackbar(
          message: response.data['message'],
          isSuccess: response.data['data']['apply_coupon'],
        );
      }
    } catch (error) {
      debugPrint(error.toString());
    }
  }
}

final buyNowSummeryController =
    StateNotifierProvider<BuyNowSummeryController, Map<String, dynamic>>(
        (ref) => BuyNowSummeryController(ref));
