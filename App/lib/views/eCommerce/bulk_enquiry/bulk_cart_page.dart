import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/bulk_enquiry/bulk_enquiry_controller.dart';
import 'package:fishmongers/services/eCommerce/bulk_enquiry_service/bulk_enquiry_service.dart';
import 'package:fishmongers/views/eCommerce/bulk_enquiry/bulk_contact_page.dart';
import 'package:fishmongers/models/eCommerce/cart/hive_cart_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BulkCartPage extends ConsumerWidget {
  final String city;
  const BulkCartPage({super.key, required this.city});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(bulkCartControllerProvider);

    // Calculate cart total quantity (kg)
    final cartTotalKg = cartItems.fold<double>(
      0,
      (sum, item) => sum + item.productsQTY,
    );

    // Calculate cart total amount
    final cartTotalAmount = cartItems.fold<double>(
      0,
      (sum, item) => sum + (item.currentPrice * item.productsQTY),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Bulk Cart'), centerTitle: true),
      body: cartItems.isEmpty
          ? const Center(child: Text('Your bulk cart is empty'))
          : ListView.separated(
              padding: EdgeInsets.all(16.w),
              itemCount: cartItems.length,
              separatorBuilder: (_, __) => Gap(12.h),
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return Container(
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? const Color(0xFF1E2420)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    boxShadow: [
                      BoxShadow(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? Colors.transparent
                              : Colors.black.withOpacity(0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Row(
                    children: [
                      // Image (using productLogo as stored in HiveCartModel)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: CachedNetworkImage(
                          imageUrl: item.productLogo,
                          height: 60.w,
                          width: 60.w,
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              Container(color: Colors.grey[200]),
                        ),
                      ),
                      Gap(12.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item.title,
                                style: AppTextStyle(context).bodyText,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            _PriceRow(item: item),
                          ],
                        ),
                      ),
                      // Qty
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove_circle_outline),
                            onPressed: item.productsQTY > item.minOrderQuantity
                                ? () {
                                    ref
                                        .read(
                                            bulkCartControllerProvider.notifier)
                                        .updateQuantity(
                                            index, item.productsQTY - 1);
                                  }
                                : null, // Disable if at minimum
                          ),
                          GestureDetector(
                            onTap: () => _showEditQuantityDialog(context, ref,
                                index, item.productsQTY, item.minOrderQuantity),
                            child: Text('${item.productsQTY} kg',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add_circle_outline),
                            onPressed: () {
                              ref
                                  .read(bulkCartControllerProvider.notifier)
                                  .updateQuantity(index, item.productsQTY + 1);
                            },
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () {
                          ref
                              .read(bulkCartControllerProvider.notifier)
                              .removeFromCart(index);
                        },
                        icon:
                            const Icon(Icons.delete_outline, color: Colors.red),
                      ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: cartItems.isNotEmpty
          ? Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E2420)
                    : Colors.white,
                boxShadow: [
                  BoxShadow(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.transparent
                          : Colors.black.withOpacity(0.1),
                      blurRadius: 10)
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Show cart totals
                    Padding(
                      padding: EdgeInsets.only(bottom: 8.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Quantity:',
                              style: AppTextStyle(context).bodyTextSmall),
                          Text('${cartTotalKg.toStringAsFixed(1)} kg',
                              style: AppTextStyle(context)
                                  .bodyTextSmall
                                  .copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(bottom: 12.h),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total Amount:',
                              style: AppTextStyle(context)
                                  .bodyText
                                  .copyWith(fontWeight: FontWeight.bold)),
                          Text('₹${cartTotalAmount.toStringAsFixed(2)}',
                              style: AppTextStyle(context)
                                  .bodyText
                                  .copyWith(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      height: 48.h,
                      child: ElevatedButton(
                        onPressed: () async {
                          // Fetch minimum quantity from API
                          try {
                            final service =
                                ref.read(bulkEnquiryServiceProvider);
                            final response =
                                await service.getVariants(city, page: 1);
                            final bulkEnquiry = response.data['bulk_enquiry'];

                            // Parse minimum quantity - handle both string and number
                            double minimumQty = 0;
                            final minQtyValue =
                                bulkEnquiry?['minimum_order_quantity'];
                            if (minQtyValue != null) {
                              if (minQtyValue is String) {
                                minimumQty = double.tryParse(minQtyValue) ?? 0;
                              } else if (minQtyValue is num) {
                                minimumQty = minQtyValue.toDouble();
                              }
                            }

                            // Check if cart meets minimum
                            if (minimumQty > 0 && cartTotalKg < minimumQty) {
                              if (!context.mounted) return;
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Minimum Order Required'),
                                  content: Text(
                                    'Minimum order quantity is ${minimumQty.toStringAsFixed(1)} kg.\n\n'
                                    'Your current cart total is ${cartTotalKg.toStringAsFixed(1)} kg.\n\n'
                                    'Please add ${(minimumQty - cartTotalKg).toStringAsFixed(1)} kg more to proceed.',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context),
                                      child: const Text('OK'),
                                    ),
                                  ],
                                ),
                              );
                              return;
                            }
                          } catch (e) {
                            // If fetch fails, proceed without validation
                          }

                          // Proceed with OTP flow
                          if (!context.mounted) return;
                          ref
                              .read(bulkEnquiryControllerProvider.notifier)
                              .reset();
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(20.r)),
                            ),
                            builder: (ctx) => Padding(
                              padding: EdgeInsets.only(
                                  bottom: MediaQuery.of(ctx).viewInsets.bottom),
                              child: _OtpForm(city: city),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colors(context).primaryColor,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16.h),
                        ),
                        child: const Text('Enquire Now'),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}

class _PriceRow extends StatelessWidget {
  final HiveCartModel item;
  const _PriceRow({required this.item});

  @override
  Widget build(BuildContext context) {
    // currentPrice already contains the effective price (including bulk display price if set)
    // as calculated by the cart controller when adding to cart
    final totalAmount = item.currentPrice * item.productsQTY;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '₹${item.currentPrice.toStringAsFixed(2)}/kg',
          style: AppTextStyle(context)
              .bodyTextSmall
              .copyWith(color: Colors.grey[600]),
        ),
        Gap(2.h),
        Text(
          'Total: ₹${totalAmount.toStringAsFixed(2)}',
          style: AppTextStyle(context).bodyTextSmall.copyWith(
                fontWeight: FontWeight.w700,
                color: colors(context).primaryColor,
              ),
        ),
      ],
    );
  }
}

void _showEditQuantityDialog(BuildContext context, WidgetRef ref, int cartIndex,
    int currentQty, int minQty) {
  final controller = TextEditingController(text: currentQty.toString());
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Enter Quantity (kg)'),
      content: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        autofocus: true,
        decoration: InputDecoration(
          hintText: 'Minimum $minQty kg',
          suffix: const Text('kg'),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final qty = int.tryParse(controller.text) ?? minQty;
            if (qty >= minQty) {
              ref
                  .read(bulkCartControllerProvider.notifier)
                  .updateQuantity(cartIndex, qty);
              Navigator.pop(context);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Minimum quantity is $minQty kg')),
              );
            }
          },
          child: const Text('Update'),
        ),
      ],
    ),
  );
}

class _OtpForm extends ConsumerStatefulWidget {
  final String city;
  const _OtpForm({required this.city});

  @override
  ConsumerState<_OtpForm> createState() => _OtpFormState();
}

class _OtpFormState extends ConsumerState<_OtpForm> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  bool _isSendingOtp = false; // Local flag to prevent rapid taps

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(bulkEnquiryControllerProvider);

    // Listen to success
    ref.listen(bulkEnquiryControllerProvider, (previous, next) {
      // Reset sending flag when OTP is sent or error occurs
      if (_isSendingOtp && (next.isOtpSent || next.error != null)) {
        setState(() {
          _isSendingOtp = false;
        });
      }

      // Success flow -> move to address page
      if ((previous?.isVerified ?? false) == false && next.isVerified) {
        if (Navigator.canPop(context)) {
          Navigator.pop(context); // Close OTP sheet
        }
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const BulkContactPage()),
        );
      }

      // Error flow -> show popup instead of silent snackbar
      if (next.error != null && next.error!.isNotEmpty) {
        showDialog(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('OTP Verification Failed'),
            content: Text(next.error!),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    });

    return Padding(
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Verify Phone Number',
              style: AppTextStyle(context).subTitle,
              textAlign: TextAlign.center),
          Gap(24.h),
          if (!state.isOtpSent) ...[
            TextField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r)),
                prefixText: '+91 ',
              ),
              keyboardType: TextInputType.phone,
            ),
            Gap(16.h),
            ElevatedButton(
              onPressed: (state.isLoading || _isSendingOtp)
                  ? null
                  : () {
                      if (_phoneController.text.length < 10) return;
                      // Set flag immediately to prevent rapid taps
                      setState(() {
                        _isSendingOtp = true;
                      });
                      ref
                          .read(bulkEnquiryControllerProvider.notifier)
                          .sendOtp(_phoneController.text, widget.city);
                    },
              child: (state.isLoading || _isSendingOtp)
                  ? const CircularProgressIndicator()
                  : const Text('Send OTP'),
            ),
          ] else ...[
            Text('Enter OTP sent to ${_phoneController.text}',
                textAlign: TextAlign.center),
            Gap(16.h),
            TextField(
              controller: _otpController,
              decoration: InputDecoration(
                labelText: 'OTP',
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r)),
              ),
              keyboardType: TextInputType.number,
            ),
            if (state.devOtp != null)
              Padding(
                padding: const EdgeInsets.only(top: 8.0),
                child: Text('Dev OTP: ${state.devOtp}',
                    style: TextStyle(color: Colors.green, fontSize: 12.sp)),
              ),
            Gap(16.h),
            ElevatedButton(
              onPressed: state.isLoading
                  ? null
                  : () {
                      ref
                          .read(bulkEnquiryControllerProvider.notifier)
                          .verifyOtp(
                              _phoneController.text, _otpController.text);
                    },
              child: state.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('Verify & Enquire'),
            ),
          ],
          Gap(24.h),
        ],
      ),
    );
  }
}
