import 'package:fishmongers/models/eCommerce/product/product.dart' as prod;
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';

/// Temporary utility to convert Product to ProductVariant for compatibility
/// TODO: Remove this once all views use ProductVariant directly
class ProductConverter {
  static ProductVariant productToVariant(prod.Product product) {
    return ProductVariant(
      id: product.variantId ?? product.id,
      productId: product.id,
      name: product.variantName ?? '',
      fullName: product.variantName != null
          ? '${product.name} (${product.variantName})'
          : product.name,
      slug: '',
      sku: '',
      thumbnail: product.thumbnail,
      shortDescription: '',
      description: '',
      price: product.price,
      discountPrice: product.discountPrice,
      discountRate: product.discountPercentage,
      buyPrice: product.price,
      stock: product.quantity ?? 0,
      quantity: product.quantity ?? 0,
      minOrderQuantity: 1,
      images: product.images.isNotEmpty ? product.images : [product.thumbnail],
      video: null,
      product: ProductInfo(
        id: product.id,
        name: product.name,
        code: '',
        brand:
            product.brand != null ? Brand(id: 0, name: product.brand!) : null,
        categories: [],
        shop: Shop(
          id: product.shop.id,
          name: product.shop.name,
          logo: product.shop.logo ?? '',
          rating: product.shop.rating ?? 0.0,
          deliveryCharge: product.shop.deliveryCharge ?? 0.0,
          deliveryChargeType: product.shop.deliveryChargeType ?? '',
        ),
      ),
      averageRating: product.rating,
      reviewsCount: int.tryParse(product.totalReviews ?? '0') ?? 0,
      unit: 'N/A',
      unitMeasurementAdd: 0.0,
      weightGrams: 0,
      weight: product.weight,
      pieces: product.pieces,
      serves: product.serves,
      isActive: true,
      isApprove: true,
      isNew: false,
      isFavorite: product.isFavorite,
      deliveryWindow:
          product.deliveryWindow, // Copy delivery window from Product
    );
  }

  static prod.Product variantToProduct(ProductVariant variant) {
    return prod.Product(
      id: variant.productId,
      name: variant.product.name,
      thumbnail: variant.thumbnail ?? variant.images.firstOrNull ?? '',
      price: variant.price,
      discountPrice: variant.discountPrice,
      discountPercentage: variant.discountRate,
      rating: variant.averageRating,
      totalReviews: variant.reviewsCount.toString(),
      totalSold: '0', // Not available in variant usually, or need to fetch
      quantity: variant.stock,
      colors: [], // Not available directly or simplified
      productSizeList: [], // Not available directly
      isFavorite: variant.isFavorite,
      brand: variant.product.brand?.name,
      shop: prod.Shop(
        id: variant.product.shop.id,
        name: variant.product.shop.name,
        logo: variant.product.shop.logo,
        rating: variant.product.shop.rating,
        deliveryCharge: variant.product.shop.deliveryCharge,
        deliveryChargeType: variant.product.shop.deliveryChargeType,
      ),
      variantId: variant.id,
      variantName: variant.name,
      deliveryWindow: variant.deliveryWindow,
      images: variant.images,
      weight: variant.weight,
      pieces: variant.pieces,
      serves: variant.serves,
    );
  }
}
