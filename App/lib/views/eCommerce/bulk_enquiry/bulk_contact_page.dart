import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_enquiry_controller.dart';
import 'package:fishmongers/services/eCommerce/bulk_enquiry_service/bulk_enquiry_service.dart';

class BulkContactPage extends ConsumerStatefulWidget {
  const BulkContactPage({super.key});

  @override
  ConsumerState<BulkContactPage> createState() => _BulkContactPageState();
}

class _BulkContactPageState extends ConsumerState<BulkContactPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _address1Controller = TextEditingController();
  final TextEditingController _address2Controller = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();

  @override
  void dispose() {
    _address1Controller.dispose();
    _address2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Delivery Address'), centerTitle: true),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24.w),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(Icons.location_on, size: 64.w, color: Colors.orange[600]),
              Gap(12.h),
              Text(
                'Almost done! Please share your delivery address.',
                style: AppTextStyle(context).title,
                textAlign: TextAlign.center,
              ),
              Gap(24.h),
              _buildField(
                controller: _address1Controller,
                label: 'Address Line 1',
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              Gap(16.h),
              _buildField(
                controller: _address2Controller,
                label: 'Address Line 2 (Optional)',
              ),
              Gap(16.h),
              _buildField(
                controller: _cityController,
                label: 'City / Town',
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              Gap(16.h),
              _buildField(
                controller: _stateController,
                label: 'State',
                validator: (value) =>
                    value == null || value.trim().isEmpty ? 'Required' : null,
              ),
              Gap(16.h),
              _buildField(
                controller: _pincodeController,
                label: 'Pincode',
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Required';
                  }
                  if (value.trim().length < 4) {
                    return 'Enter a valid pincode';
                  }
                  return null;
                },
              ),
              Gap(32.h),
              Padding(
                padding: EdgeInsets.only(top: 16.h),
                child: ElevatedButton(
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState?.validate() != true) return;
                    await _submitOrder();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r)),
                  ),
                  child: const Text('Submit Order'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.r)),
      ),
    );
  }

  Future<void> _submitOrder() async {
    // Show loading
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final state = ref.read(bulkEnquiryControllerProvider);
      final cart = ref.read(bulkCartControllerProvider);

      // Prepare order data
      final orderData = {
        'customer_phone': state.customerPhone ?? '',
        'customer_name': null,
        'city': state.city ?? '',
        'items': cart.map((item) {
          return {
            'productId': item.productId,
            'productLogo': item.productLogo,
            'title': item.title,
            'price': item.price,
            'currentPrice': item.currentPrice,
            'quantity': item.productsQTY,
            'shop_id': item.shopId, // Add shop_id to items
          };
        }).toList(),
        'total_amount': cart.fold<double>(
          0,
          (sum, item) => sum + (item.currentPrice * item.productsQTY),
        ),
        'delivery_address': {
          'address_line_1': _address1Controller.text.trim(),
          'address_line_2': _address2Controller.text.trim(),
          'city': _cityController.text.trim(),
          'state': _stateController.text.trim(),
          'pincode': _pincodeController.text.trim(),
        },
      };

      // Submit to API
      final response =
          await ref.read(bulkEnquiryServiceProvider).submitOrder(orderData);

      if (!mounted) return;
      Navigator.pop(context); // Close loading

      if (response.statusCode == 201) {
        await _showSuccessDialog(state.contactPhone);
      } else {
        throw Exception('Failed to submit order');
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> _showSuccessDialog(String? phone) async {
    // Clear bulk cart immediately after placing order
    await ref.read(bulkCartControllerProvider.notifier).clearCart();

    // Prefer the phone passed in; fallback to controller state in case caller sent null
    final String? phoneNumber = (phone != null && phone.isNotEmpty)
        ? phone
        : ref.read(bulkEnquiryControllerProvider).contactPhone;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 72),
            Gap(16.h),
            _buildSuccessMessage(phoneNumber),
            if (phoneNumber != null && phoneNumber.isNotEmpty) ...[
              Gap(8.h),
              TextButton.icon(
                onPressed: () => _launchPhone(phoneNumber),
                icon: const Icon(Icons.phone),
                label: Text(
                  phoneNumber,
                  style: AppTextStyle(context)
                      .bodyText
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(dialogContext).pop(); // close dialog
              if (Navigator.canPop(context)) {
                Navigator.of(context).pop(); // leave address page
              }
              // Reset state for next enquiry
              ref.read(bulkEnquiryControllerProvider.notifier).reset();
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessMessage(String? phone) {
    return Text(
      'Your order has been placed successfully. Our executive will connect with you shortly or you can contact us',
      textAlign: TextAlign.center,
      style: AppTextStyle(context).bodyText,
    );
  }

  Future<void> _launchPhone(String phone) async {
    final uri = Uri(scheme: 'tel', path: phone);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
}
