import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/data.dart';
import 'package:fishmongers/models/eCommerce/flash_sales_list_model/running_flash_sale.dart';
import 'package:fishmongers/models/eCommerce/product/product_variant.dart';
import 'package:fishmongers/services/eCommerce/flash_sales/flash_sales_service.dart';

final flashSalesListControllerProvider =
    StateNotifierProvider<FlashSalesListController, bool>((ref) {
  return FlashSalesListController(ref);
});

class FlashSalesListController extends StateNotifier<bool> {
  final Ref ref;
  FlashSalesListController(this.ref) : super(false) {
    getFlashSalesList();
  }

  List<RunningFlashSale> runningFlashSales = [];
  List<RunningFlashSale> inComingFlashSales = [];

  Future<void> getFlashSalesList() async {
    try {
      state = true;
      final response = await ref.read(flashSalesServiceProvider).getFlashSalesList();

      final data = response.data['data'];
      if(data != null && data is Map<String, dynamic>){
        Data saleData = Data.fromMap(data);
        runningFlashSales = saleData.runningFlashSale;
        inComingFlashSales = saleData.incomingFlashSale;
      } else {
        runningFlashSales = [];
        inComingFlashSales = [];
      }

      state = false;
    } catch (e, stk) {
      state = false;
      debugPrint(e.toString());
      debugPrint(stk.toString());
    }
  }
}

final flashSaleDetailsControllerProvider =
    StateNotifierProvider<FlashSalesDetailsController, bool>((ref) {
  return FlashSalesDetailsController(ref);
});

class FlashSalesDetailsController extends StateNotifier<bool> {
  final Ref ref;
  FlashSalesDetailsController(this.ref) : super(false);
  
  List<ProductVariant> _variants = [];
  List<ProductVariant> get variants => _variants;

  String? _thumbnail;
  String? get thumbnail => _thumbnail;

  DateTime? _endTime;
  DateTime? get endTime => _endTime;

  Future<void> getFlashSalesDetails({required int id}) async {
    try {
      state = true;
      final response =
          await ref.read(flashSalesServiceProvider).getFlashSalesDetail(id: id);
      final responseData = response.data['data'];
      
      // Try to get variants, fall back to products for backward compatibility
      if (responseData["variants"] != null) {
        final List<dynamic> data = responseData["variants"];
        _variants = data.map((variant) => ProductVariant.fromMap(variant)).toList();
      } else if (responseData["products"] != null) {
        // Legacy support - convert products to variants if needed
        _variants = [];
      }
      
      
      // Get thumbnail and end time from flash_sale object
      if (responseData['flash_sale'] != null) {
        _thumbnail = responseData['flash_sale']['thumbnail'];
        try {
          _endTime = DateTime.parse(responseData['flash_sale']['end_date']);
        } catch (e) {
          debugPrint("Error parsing end date: $e");
        }
      } else {
        _thumbnail = responseData['thumbnail'];
      }
      
      state = false;
    } catch (e, stk) {
      state = false;
      debugPrint(e.toString());
      debugPrint(stk.toString());
    }
  }
}
