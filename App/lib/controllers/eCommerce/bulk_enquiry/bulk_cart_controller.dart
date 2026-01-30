import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/models/eCommerce/bulk_enquiry/bulk_product.dart';

// Provider for Bulk Cart Controller
final bulkCartControllerProvider =
    StateNotifierProvider<BulkCartController, List<HiveCartModel>>((ref) {
  return BulkCartController();
});

class BulkCartController extends StateNotifier<List<HiveCartModel>> {
  BulkCartController() : super([]) {
    _loadCart();
  }

  Future<void> _loadCart() async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);
    state = box.values.toList();
  }

  // New method for adding BulkVariant to cart
  Future<void> addBulkVariantToCart(
    BulkVariant variant,
    int quantity,
    BulkProduct product,
  ) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);

    final double effectivePrice = variant.effectivePrice;
    
    // Create proper title with fallback
    final String variantTitle = variant.displayName.isNotEmpty 
        ? variant.displayName 
        : '${product.name}${variant.name.isNotEmpty ? ' - ${variant.name}' : ''}';

    // Check if item exists
    final index = state.indexWhere((item) => item.productId == variant.id);

    if (index != -1) {
      // Update quantity
      final existingItem = state[index];
      existingItem.productsQTY += quantity;
      existingItem.price = variant.price;
      existingItem.currentPrice = effectivePrice;
      existingItem.discountPrice = variant.discountPrice;
      await box.putAt(index, existingItem);
    } else {
      // Add new item
      final newItem = HiveCartModel(
        shopId: product.shopId ?? 0,
        shopLogo: '',
        deliveryCharge: 0,
        shopName: product.shopName ?? '',
        review: 0,
        productId: variant.id,
        productLogo: variant.thumbnail ?? product.thumbnail ?? '',
        title: variantTitle,
        price: variant.price,
        currentPrice: effectivePrice,
        discountPrice: variant.discountPrice,
        color: '',
        size: '',
        unit: 'kg',
        productsQTY: quantity,
        minOrderQuantity: variant.minOrderQuantity,
      );
      await box.add(newItem);
    }

    state = box.values.toList();
  }

  // New method for adding parent product to cart
  Future<void> addParentProductToCart(
    BulkProduct product,
    int quantity,
  ) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);

    final double effectivePrice = product.parentDisplayPrice ?? 0;

    // Check if item exists
    final index = state.indexWhere((item) => item.productId == product.id);

    if (index != -1) {
      // Update quantity
      final existingItem = state[index];
      existingItem.productsQTY += quantity;
      existingItem.price = effectivePrice;
      existingItem.currentPrice = effectivePrice;
      await box.putAt(index, existingItem);
    } else {
      // Add new item
      final newItem = HiveCartModel(
        shopId: product.shopId ?? 0,
        shopLogo: '',
        deliveryCharge: 0,
        shopName: product.shopName ?? '',
        review: 0,
        productId: product.id,
        productLogo: product.thumbnail ?? '',
        title: product.name,
        price: effectivePrice,
        currentPrice: effectivePrice,
        discountPrice: 0,
        color: '',
        size: '',
        unit: 'kg',
        productsQTY: quantity,
        minOrderQuantity: product.minOrderQuantity,
      );
      await box.add(newItem);
    }

    state = box.values.toList();
  }

  // Legacy method for backward compatibility
  Future<void> addToCart(ProductVariant variant, int quantity) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);

    final double originalPrice =
        (variant.price > 0) ? variant.price.toDouble() : variant.discountPrice;
    final double discountedPrice =
        (variant.discountPrice > 0) ? variant.discountPrice.toDouble() : 0;

    final double effectivePrice = variant.bulkDisplayPrice != null
        ? variant.bulkDisplayPrice!
        : (discountedPrice > 0 && discountedPrice < originalPrice
            ? discountedPrice
            : originalPrice);

    final index = state.indexWhere((item) => item.productId == variant.id);

    if (index != -1) {
      final existingItem = state[index];
      existingItem.productsQTY += quantity;
      existingItem.price = originalPrice;
      existingItem.currentPrice = effectivePrice;
      existingItem.discountPrice = discountedPrice;
      await box.putAt(index, existingItem);
    } else {
      final newItem = HiveCartModel(
        shopId: variant.product.shop.id,
        shopLogo: variant.product.shop.logo,
        deliveryCharge: 0,
        shopName: variant.product.shop.name,
        review: variant.averageRating ?? 0,
        productId: variant.id,
        productLogo: variant.thumbnail,
        title: variant.displayName,
        price: originalPrice,
        currentPrice: effectivePrice,
        discountPrice: discountedPrice,
        color: '',
        size: '',
        unit: variant.unit,
        productsQTY: quantity,
        minOrderQuantity: variant.minOrderQuantity,
      );
      await box.add(newItem);
    }

    state = box.values.toList();
  }

  Future<void> removeFromCart(int index) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);
    await box.deleteAt(index);
    state = box.values.toList();
  }

  Future<void> updateQuantity(int index, int quantity) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);
    final item = state[index];
    if (quantity < item.minOrderQuantity) {
      removeFromCart(index);
      return;
    }

    item.productsQTY = quantity;
    await box.putAt(index, item);
    state = box.values.toList();
  }

  Future<void> clearCart() async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);
    await box.clear();
    state = [];
  }

  double get totalAmount {
    return state.fold(
        0, (total, item) => total + (_effectivePrice(item) * item.productsQTY));
  }

  int get itemCount => state.length;

  double _effectivePrice(HiveCartModel item) {
    // Priority: currentPrice (bulk display price) > discountPrice > price
    if (item.currentPrice > 0) return item.currentPrice;
    if (item.discountPrice > 0 && item.discountPrice < item.price) {
      return item.discountPrice;
    }
    return item.price;
  }
}
