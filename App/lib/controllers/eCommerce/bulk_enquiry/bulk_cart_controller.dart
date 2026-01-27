import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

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

  Future<void> addToCart(ProductVariant variant, int quantity) async {
    final box = await Hive.openBox<HiveCartModel>(AppConstants.bulkCartBox);

    // If bulkDisplayPrice is set, use it directly as the effective price
    // Otherwise, calculate based on discountPrice vs price
    final double originalPrice =
        (variant.price > 0) ? variant.price.toDouble() : variant.discountPrice;
    final double discountedPrice =
        (variant.discountPrice > 0) ? variant.discountPrice.toDouble() : 0;

    // Use bulkDisplayPrice if available, otherwise use standard discount logic
    final double effectivePrice = variant.bulkDisplayPrice != null
        ? variant.bulkDisplayPrice!
        : (discountedPrice > 0 && discountedPrice < originalPrice
            ? discountedPrice
            : originalPrice);

    // Check if item exists
    final index = state.indexWhere((item) =>
        item.productId ==
        variant
            .id); // productId in HiveCartModel is actually Variant ID based on usage

    if (index != -1) {
      // Update quantity
      final existingItem = state[index];
      existingItem.productsQTY += quantity;
      // Refresh pricing to keep in sync with latest values
      existingItem.price = originalPrice;
      existingItem.currentPrice = effectivePrice;
      existingItem.discountPrice = discountedPrice;
      await box.putAt(index, existingItem);
    } else {
      // Add new item
      final newItem = HiveCartModel(
        shopId: variant.product.shop.id,
        shopLogo: variant.product.shop.logo,
        deliveryCharge: 0, // Bulk usually handled differently
        shopName: variant.product.shop.name,
        review: variant.averageRating ?? 0,
        productId: variant.id, // Storing Variant ID here
        productLogo: variant.thumbnail,
        title: variant.displayName,
        price: originalPrice,
        currentPrice: effectivePrice,
        discountPrice: discountedPrice,
        color: '', // N/A for now unless handled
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
    if (item.discountPrice > 0 && item.discountPrice < item.price) {
      return item.discountPrice;
    }
    if (item.currentPrice > 0) return item.currentPrice;
    return item.price;
  }
}
