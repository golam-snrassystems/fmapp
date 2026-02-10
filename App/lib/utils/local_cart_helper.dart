import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/cart/cart_product.dart';

/// Helper class for managing guest cart in local storage
class LocalCartHelper {
  static const String _cartBoxKey = 'guest_cart_items';
  
  /// Get the local cart box
  static Box _getCartBox() {
    return Hive.box(AppConstants.userBox);
  }
  
  /// Get all local cart items
  static List<CartItem> getLocalCartItems() {
    final box = _getCartBox();
    final cartData = box.get(_cartBoxKey, defaultValue: <dynamic>[]);
    
    if (cartData is List) {
      return cartData
          .map((item) {
            try {
              // Ensure item is properly cast to Map<String, dynamic>
              final itemMap = item is Map<String, dynamic> 
                  ? item 
                  : Map<String, dynamic>.from(item as Map);
              return CartItem.fromJson(itemMap);
            } catch (e) {
              print('Error parsing cart item: $e');
              return null;
            }
          })
          .whereType<CartItem>()
          .toList();
    }
    
    return [];
  }
  
  /// Save cart items to local storage
  static Future<void> saveLocalCartItems(List<CartItem> items) async {
    final box = _getCartBox();
    final cartData = items.map((item) => item.toJson()).toList();
    await box.put(_cartBoxKey, cartData);
  }
  
  /// Add item to local cart
  static Future<void> addToLocalCart({
    required int productId,
    required int? productVariantId,
    required int quantity,
    required Map<String, dynamic> productDetails,
  }) async {
    final items = getLocalCartItems();
    
    // Find existing cart item for this shop
    CartItem? existingCartItem;
    int? existingCartItemIndex;
    
    for (int i = 0; i < items.length; i++) {
      if (items[i].shopId == productDetails['shop_id']) {
        existingCartItem = items[i];
        existingCartItemIndex = i;
        break;
      }
    }
    
    CartProduct newProduct = CartProduct(
      id: productId,
      productVariantId: productVariantId,
      quantity: quantity,
      minOrderQuantity: productDetails['min_order_quantity'] ?? 1,
      productStock: productDetails['stock'] ?? 0,
      name: productDetails['name'] ?? '',
      thumbnail: productDetails['thumbnail'],
      brand: productDetails['brand'],
      price: (productDetails['price'] ?? 0).toDouble(),
      discountPrice: (productDetails['discount_price'] ?? 0).toDouble(),
      discountPercentage: (productDetails['discount_percentage'] ?? 0).toDouble(),
      rating: (productDetails['rating'] ?? 0).toDouble(),
      totalReviews: (productDetails['total_reviews'] ?? 0).toString(),
      totalSold: (productDetails['total_sold'] ?? 0).toString(),
      color: null,
      size: null,
      unit: productDetails['unit'],
    );
    
    if (existingCartItem != null && existingCartItemIndex != null) {
      // Check if product already exists in this shop's cart
      int existingProductIndex = existingCartItem.cartProduct.indexWhere(
        (p) => p.id == productId && p.productVariantId == productVariantId,
      );
      
      if (existingProductIndex != -1) {
        // Update quantity
        existingCartItem.cartProduct[existingProductIndex] = CartProduct(
          id: newProduct.id,
          productVariantId: newProduct.productVariantId,
          quantity: existingCartItem.cartProduct[existingProductIndex].quantity + quantity,
          minOrderQuantity: newProduct.minOrderQuantity,
          productStock: newProduct.productStock,
          name: newProduct.name,
          thumbnail: newProduct.thumbnail,
          brand: newProduct.brand,
          price: newProduct.price,
          discountPrice: newProduct.discountPrice,
          discountPercentage: newProduct.discountPercentage,
          rating: newProduct.rating,
          totalReviews: newProduct.totalReviews,
          totalSold: newProduct.totalSold,
          color: newProduct.color,
          size: newProduct.size,
          unit: newProduct.unit,
        );
      } else {
        // Add new product to existing shop cart
        existingCartItem.cartProduct.add(newProduct);
      }
      
      // Update the cart item with the latest delivery window and shop delivery info
      final updatedCartItem = CartItem(
        shopId: existingCartItem.shopId,
        shopName: existingCartItem.shopName,
        shopLogo: existingCartItem.shopLogo,
        shopRating: existingCartItem.shopRating,
        cartProduct: existingCartItem.cartProduct,
        hasGift: existingCartItem.hasGift,
        latitude: productDetails['latitude'] != null ? double.tryParse(productDetails['latitude'].toString()) : existingCartItem.latitude,
        longitude: productDetails['longitude'] != null ? double.tryParse(productDetails['longitude'].toString()) : existingCartItem.longitude,
        deliveryRadiusKm: existingCartItem.deliveryRadiusKm,
        deliveryWindow: productDetails['delivery_window']?.toString() ?? existingCartItem.deliveryWindow,
        deliveryCharge: productDetails['shop_delivery_charge'] != null ? (productDetails['shop_delivery_charge'] as num).toDouble() : existingCartItem.deliveryCharge,
        deliveryChargeType: productDetails['shop_delivery_charge_type']?.toString() ?? existingCartItem.deliveryChargeType,
      );
      
      items[existingCartItemIndex] = updatedCartItem;
    } else {
      // Create new cart item for this shop
      final newCartItem = CartItem(
        shopId: productDetails['shop_id'] ?? 0,
        shopName: productDetails['shop_name'] ?? '',
        shopLogo: productDetails['shop_logo'] ?? '',
        shopRating: (productDetails['shop_rating'] ?? 0).toString(),
        cartProduct: [newProduct],
        latitude: productDetails['latitude'] != null ? double.tryParse(productDetails['latitude'].toString()) : null,
        longitude: productDetails['longitude'] != null ? double.tryParse(productDetails['longitude'].toString()) : null,
        deliveryWindow: productDetails['delivery_window']?.toString(),
        deliveryCharge: productDetails['shop_delivery_charge'] != null ? (productDetails['shop_delivery_charge'] as num).toDouble() : null,
        deliveryChargeType: productDetails['shop_delivery_charge_type']?.toString(),
      );
      
      items.add(newCartItem);
    }
    
    await saveLocalCartItems(items);
  }
  
  /// Increment product quantity in local cart
  static Future<bool> incrementLocalCart({
    required int productId,
    required int? productVariantId,
  }) async {
    final items = getLocalCartItems();
    bool updated = false;
    
    for (var cartItem in items) {
      for (int i = 0; i < cartItem.cartProduct.length; i++) {
        final product = cartItem.cartProduct[i];
        if (product.id == productId && product.productVariantId == productVariantId) {
          // Check stock
          if (product.quantity + 1 <= product.productStock) {
            // Create new instance with incremented quantity
            cartItem.cartProduct[i] = CartProduct(
              id: product.id,
              productVariantId: product.productVariantId,
              quantity: product.quantity + 1,
              minOrderQuantity: product.minOrderQuantity,
              productStock: product.productStock,
              name: product.name,
              thumbnail: product.thumbnail,
              brand: product.brand,
              price: product.price,
              discountPrice: product.discountPrice,
              discountPercentage: product.discountPercentage,
              rating: product.rating,
              totalReviews: product.totalReviews,
              totalSold: product.totalSold,
              color: product.color,
              size: product.size,
              unit: product.unit,
            );
            updated = true;
            break;
          }
        }
      }
      if (updated) break;
    }
    
    if (updated) {
      await saveLocalCartItems(items);
    }
    
    return updated;
  }
  
  /// Decrement product quantity in local cart
  static Future<bool> decrementLocalCart({
    required int productId,
    required int? productVariantId,
  }) async {
    final items = getLocalCartItems();
    bool updated = false;
    
    for (var cartItem in items) {
      for (int i = 0; i < cartItem.cartProduct.length; i++) {
        final product = cartItem.cartProduct[i];
        if (product.id == productId && product.productVariantId == productVariantId) {
          if (product.quantity > product.minOrderQuantity) {
            // Create new instance with decremented quantity
            cartItem.cartProduct[i] = CartProduct(
              id: product.id,
              productVariantId: product.productVariantId,
              quantity: product.quantity - 1,
              minOrderQuantity: product.minOrderQuantity,
              productStock: product.productStock,
              name: product.name,
              thumbnail: product.thumbnail,
              brand: product.brand,
              price: product.price,
              discountPrice: product.discountPrice,
              discountPercentage: product.discountPercentage,
              rating: product.rating,
              totalReviews: product.totalReviews,
              totalSold: product.totalSold,
              color: product.color,
              size: product.size,
              unit: product.unit,
            );
            updated = true;
          }
          break;
        }
      }
      if (updated) break;
    }
    
    if (updated) {
      await saveLocalCartItems(items);
    }
    
    return updated;
  }
  
  /// Remove product from local cart
  static Future<void> removeFromLocalCart({
    required int productId,
    required int? productVariantId,
  }) async {
    final items = getLocalCartItems();
    
    for (var cartItem in items) {
      cartItem.cartProduct.removeWhere(
        (p) => p.id == productId && p.productVariantId == productVariantId,
      );
    }
    
    // Remove empty cart items
    items.removeWhere((cartItem) => cartItem.cartProduct.isEmpty);
    
    await saveLocalCartItems(items);
  }
  
  /// Clear all local cart items
  static Future<void> clearLocalCart() async {
    final box = _getCartBox();
    await box.delete(_cartBoxKey);
  }
  
  /// Get cart item count
  static int getLocalCartCount() {
    final items = getLocalCartItems();
    int count = 0;
    for (var cartItem in items) {
      for (var product in cartItem.cartProduct) {
        count += product.quantity;
      }
    }
    return count;
  }
}
