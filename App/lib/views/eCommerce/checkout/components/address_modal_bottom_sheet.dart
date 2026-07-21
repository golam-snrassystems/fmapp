import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/custom_transparent_button.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/controllers/eCommerce/cart/cart_controller.dart';
import 'package:fishmongers/controllers/eCommerce/category/category_controller.dart';
import 'package:fishmongers/controllers/eCommerce/flash_sales/flash_sales_controller.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:fishmongers/services/common/google_distance_service_provider.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_card.dart';
import 'package:fishmongers/views/eCommerce/location/pincode_entry_view.dart';

class AddressModalBottomSheet extends ConsumerStatefulWidget {
  final bool? isGift;
  final bool?
      isLocationSelection; // For selecting location to filter shops/products
  final List<dynamic>?
      shopsInCart; // Shop data for filtering addresses by delivery range
  const AddressModalBottomSheet(
      {super.key, this.isGift, this.isLocationSelection, this.shopsInCart});

  @override
  ConsumerState<AddressModalBottomSheet> createState() =>
      _AddressModalBottomSheetState();
}

class _AddressModalBottomSheetState
    extends ConsumerState<AddressModalBottomSheet> {
  final EdgeInsets _edgeInsets =
      EdgeInsets.symmetric(horizontal: 20.w).copyWith(bottom: 20.h, top: 60.h);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(addressControllerProvider.notifier).getAddress();
    });
  }

  void _handleEditTap(BuildContext context, AddAddress address) {
    context.nav.popAndPushNamed(
      Routes.getAddUpdateAddressViewRouteName(AppConstants.appServiceName),
      arguments: address,
    );
  }

  void _handleDeleteTap(BuildContext context, AddAddress address) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Address'),
        content: Text(
            'Are you sure you want to delete this address?\n\n${address.addressLine}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && address.addressId != null) {
      // Delete the address
      final result = await ref
          .read(addressControllerProvider.notifier)
          .deleteAddress(addressId: address.addressId!);

      if (result.isSuccess) {
        // Refresh address list
        ref.read(addressControllerProvider.notifier).getAddress();

        // Show success message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Address deleted successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Show error message
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _handleTap(AddAddress address) async {
    final hive = ref.read(hiveServiceProvider);
    
    if (widget.isLocationSelection == true) {
      // Get current selected address ID
      final currentAddress = ref.read(selectedLocationAddress);
      final currentAddressId = currentAddress?.addressId;
      final newAddressId = address.addressId;

      // Set as location address for filtering
      ref.read(selectedLocationAddress.notifier).state = address;

      // CRITICAL: Save to Hive so search service can read it
      await hive.saveSelectedLocationAddress(address: address);
      debugPrint('✅ Saved location address to Hive: ${address.addressLine}');

      // If address has changed, clear cart
      if (currentAddressId != null &&
          newAddressId != null &&
          currentAddressId != newAddressId) {
        debugPrint(
            '🗑️ Location address changed from $currentAddressId to $newAddressId. Clearing cart...');
        // Clear cart (handles both logged-in and guest users)
        await ref.read(cartControllerProvider.notifier).clearLocalCart();
      }

      // Store the new address ID
      if (newAddressId != null) {
        await hive.setLastSelectedAddressId(newAddressId);
      }
    } else if (widget.isGift == true) {
      ref.read(selectedGiftDeliveryAddress.notifier).state = address;
    } else {
      // Normal delivery selection (Checkout)
      ref.read(selectedDeliveryAddress.notifier).state = address;
      
      // Also update location selection so product listing matches the checkout address
      ref.read(selectedLocationAddress.notifier).state = address;
      await hive.saveSelectedLocationAddress(address: address);
      
      if (address.addressId != null) {
        await hive.setLastSelectedAddressId(address.addressId);
      }
    }
    context.nav.pop(true);
  }

  Future<List<AddAddress>>? _filteredAddressesFuture;
  List<AddAddress>? _lastAddressList;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateFilteredAddresses();
  }

  void _updateFilteredAddresses() {
    final addressList =
        ref.read(addressControllerProvider.notifier).addressList;
    // Only update if address list has changed
    if (_lastAddressList != addressList) {
      _lastAddressList = addressList;
      setState(() {
        _filteredAddressesFuture = _filterAddressesByDeliveryRange(addressList);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch for changes to trigger rebuild and filter update
    ref.listen(addressControllerProvider, (previous, next) {
      _updateFilteredAddresses();
    });

    // Also check if notifier list changed directly (for cases where state bool didn't change but list did)
    final addressList =
        ref.watch(addressControllerProvider.notifier).addressList;
    if (_lastAddressList != addressList) {
      _updateFilteredAddresses();
    }

    final isLoading = ref.watch(addressControllerProvider);

    return Stack(
      children: [
        _buildAddressList(context, isLoading),
        _buildHeader(context),
        _buildAddNewButton(context),
      ],
    );
  }

  Widget _buildAddressList(BuildContext context, bool isLoading) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.9,
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : FutureBuilder<List<AddAddress>>(
              future: _filteredAddressesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final filteredAddresses = snapshot.data ?? [];

                // Determine which address is currently selected
                AddAddress? currentlySelectedAddress;
                if (widget.isLocationSelection == true) {
                  currentlySelectedAddress = ref.watch(selectedLocationAddress);
                } else if (widget.isGift == true) {
                  currentlySelectedAddress =
                      ref.watch(selectedGiftDeliveryAddress);
                } else {
                  currentlySelectedAddress = ref.watch(selectedDeliveryAddress);

                  // Prioritize browsing location (Pincode) if it's a temporary address
                  // This ensures the "Currently Selected" section shows the active pincode
                  // even if a saved address was auto-selected as default in the background.
                  final browsingLocation = ref.watch(selectedLocationAddress);
                  if (browsingLocation != null &&
                      (browsingLocation.addressId == null ||
                          browsingLocation.addressType == 'current_location')) {
                    currentlySelectedAddress = browsingLocation;
                  }
                }

                final selectedAddressId = currentlySelectedAddress?.addressId;

                // Logic to show "Current Location" / Temporary address if selected
                final isCurrentLocationSelected =
                    currentlySelectedAddress != null &&
                        currentlySelectedAddress.addressId == null &&
                        (currentlySelectedAddress.addressType ==
                                'current_location' ||
                            (currentlySelectedAddress.pincode != null &&
                                currentlySelectedAddress.pincode!.isNotEmpty));

                if (filteredAddresses.isEmpty && !isCurrentLocationSelected) {
                  // If completely empty and no current location selected
                  final String emptyTitle = widget.isLocationSelection == true
                      ? 'No saved addresses'
                      : 'No addresses within delivery range';
                  final String emptySubtitle = widget.isLocationSelection ==
                          true
                      ? 'Add a new address to get started'
                      : 'Please add a new address within the shop\'s delivery area';

                  return Padding(
                    padding: _edgeInsets,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.location_off,
                              size: 64.sp, color: EcommerceAppColor.gray),
                          SizedBox(height: 16.h),
                          Text(
                            emptyTitle,
                            style: AppTextStyle(context).bodyText,
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            emptySubtitle,
                            style: AppTextStyle(context).bodyTextSmall.copyWith(
                                  color: EcommerceAppColor.gray,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Padding(
                  padding: _edgeInsets,
                  child: Scrollbar(
                    child: ListView(
                      padding: EdgeInsets.only(bottom: 150.h),
                      children: [
                        // 1. Show Currently Selected (if it's a temporary/current location)
                        if (isCurrentLocationSelected)
                          Padding(
                            padding: EdgeInsets.only(bottom: 16.h),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Currently Selected',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: colors(context).bodyTextColor,
                                  ),
                                ),
                                SizedBox(height: 8.h),
                                AddressCard(
                                  address: currentlySelectedAddress,
                                  isSelected: true,
                                  showEditButton: false,
                                  onAddLocation: currentlySelectedAddress
                                                  .pincode !=
                                              null &&
                                          currentlySelectedAddress
                                              .pincode!.isNotEmpty
                                      ? () {
                                          context.nav.pushNamed(
                                            Routes
                                                .getAddUpdateAddressViewRouteName(
                                                    AppConstants
                                                        .appServiceName),
                                            arguments: currentlySelectedAddress,
                                          );
                                        }
                                      : null,
                                ),
                                Divider(height: 30.h),
                                Text(
                                  'Saved Addresses',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.bold,
                                    color: colors(context).bodyTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // 2. Saved Addresses List
                        ...filteredAddresses.map((address) {
                          final bool isSelected =
                              selectedAddressId == address.addressId;
                          return Padding(
                            padding: EdgeInsets.only(bottom: 8.h),
                            child: AddressCard(
                              editTap: () => _handleEditTap(context, address),
                              onDelete: () =>
                                  _handleDeleteTap(context, address),
                              onTap: () => _handleTap(address),
                              onSetDefault: () async {
                                // Set as default address
                                await ref
                                    .read(addressControllerProvider.notifier)
                                    .updateAddress(
                                        addAddress:
                                            address.copyWith(isDefault: true));

                                // Refresh the list
                                ref
                                    .read(addressControllerProvider.notifier)
                                    .getAddress();
                              },
                              address: address,
                              showEditButton: true,
                              isSelected: isSelected,
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  /// Filter addresses using Google Distance Matrix API
  Future<List<AddAddress>> _filterAddressesByDeliveryRange(
      List<AddAddress> addressList) async {
    // Filter out temporary addresses and pincode-based locations
    // (only for checkout, not for location selection)
    // Use all addresses from the controller (server-side data)
    // Don't filter out 'current_location' or pincode addresses as they are valid saved addresses
    final addressesToCheck = addressList.toList();

    debugPrint('📍 Filtering ${addressesToCheck.length} addresses');

    // If no shops provided, return filtered addresses (for location selection)
    if (widget.shopsInCart == null || widget.shopsInCart!.isEmpty) {
      debugPrint(
          '✅ No shops filter required, returning all ${addressesToCheck.length} addresses');
      return addressesToCheck;
    }

    debugPrint('🏪 Filtering against ${widget.shopsInCart!.length} shops');

    try {
      final googleDistanceService = ref.read(googleDistanceServiceProvider);
      final List<AddAddress> validAddresses = [];

      // Check each address against all shops
      for (final address in addressesToCheck) {
        final addressLat = double.tryParse(address.latitude ?? '0') ?? 0.0;
        final addressLon = double.tryParse(address.longitude ?? '0') ?? 0.0;

        debugPrint('\n📍 Checking address: ${address.addressLine}');
        debugPrint('   Address coords: lat=$addressLat, lon=$addressLon');

        if (addressLat == 0.0 || addressLon == 0.0) {
          debugPrint('   ❌ Invalid address coordinates, skipping');
          continue;
        }

        bool isValidForAllShops = true;

        // Address must be within delivery range of ALL shops (intersection)
        for (final shop in widget.shopsInCart!) {
          final shopLat =
              double.tryParse(shop['latitude']?.toString() ?? '0') ?? 0.0;
          final shopLon =
              double.tryParse(shop['longitude']?.toString() ?? '0') ?? 0.0;
          final deliveryRadius = (shop['delivery_radius_km'] ?? 5.0) as double;

          debugPrint(
              '   🏪 Checking shop ${shop['shop_id']}: lat=$shopLat, lon=$shopLon, radius=${deliveryRadius}km');

          if (shopLat == 0.0 || shopLon == 0.0) {
            debugPrint(
                '   ⚠️ Shop has invalid coordinates, skipping this shop');
            continue;
          }

          final distance = await googleDistanceService.calculateDistance(
            originLat: shopLat,
            originLng: shopLon,
            destLat: addressLat,
            destLng: addressLon,
          );

          debugPrint(
              '   📏 Distance: ${distance?.toStringAsFixed(2) ?? "null"}km (limit: ${deliveryRadius}km)');

          // If distance calculation fails or exceeds radius, address is not valid
          if (distance == null || distance > deliveryRadius) {
            debugPrint('   ❌ Address OUT OF RANGE for this shop');
            isValidForAllShops = false;
            break;
          } else {
            debugPrint('   ✅ Address within range for this shop');
          }
        }

        if (isValidForAllShops) {
          debugPrint('✅ Address VALID for all shops, adding to list');
          validAddresses.add(address);
        } else {
          debugPrint('❌ Address INVALID, not within range of all shops');
        }
      }

      debugPrint(
          '\n📊 Filter result: ${validAddresses.length}/${addressesToCheck.length} addresses valid');
      return validAddresses;
    } catch (e) {
      debugPrint('❌ Error filtering addresses: $e');
      // On error, return filtered addresses as fallback
      return addressesToCheck;
    }
  }

  Widget _buildHeader(BuildContext context) {
    return Positioned(
      left: 20.w,
      right: 12.w,
      top: 5.h,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            S.of(context).savedAddress,
            style: AppTextStyle(context).subTitle,
          ),
          IconButton(
            onPressed: () {
              context.nav.pop();
            },
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildAddNewButton(BuildContext context) {
    return Positioned(
      left: 20.w,
      right: 20.w,
      bottom: 20.h,
      child: Container(
        padding: EdgeInsets.all(8),
        color: GlobalFunction.getContainerColor(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTransparentButton(
              buttonText: S.of(context).addNew,
              onTap: () {
                context.nav.popAndPushNamed(
                  Routes.getAddUpdateAddressViewRouteName(
                      AppConstants.appServiceName),
                );
              },
              borderColor: EcommerceAppColor.primary,
              buttonTextColor: EcommerceAppColor.primary,
            ),
            SizedBox(height: 8.h),
            CustomTransparentButton(
              buttonText: 'Use Pincode',
              onTap: () async {
                // Navigate to pincode entry screen WITHOUT closing the modal
                final pincodeResult = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PincodeEntryView(
                      onPincodeSelected:
                          (address, area, pincode, lat, lng) async {
                        // Get user info
                        final userInfo =
                            await ref.read(hiveServiceProvider).getUserInfo();

                        // Create prefilled address from pincode
                        final pincodeAddress = AddAddress(
                          addressId: null,
                          name: userInfo?.name ?? 'User',
                          phone: userInfo?.phone ?? '',
                          area: area,
                          flatNo: '',
                          postCode:
                              pincode, // Prefill pincode in the postal code field
                          addressLine: address,
                          addressLine2: null,
                          addressType: 'pincode',
                          latitude: lat.toString(),
                          longitude: lng.toString(),
                          isDefault: false,
                          pincode: pincode,
                        );

                        if (widget.isLocationSelection == true) {
                          // For location selection, set it and save
                          // Get current selected address for cart clearing logic
                          final currentAddress =
                              ref.read(selectedLocationAddress);

                          // Set as location address
                          ref.read(selectedLocationAddress.notifier).state =
                              pincodeAddress;

                          // Sync with selectedDeliveryAddress so it shows up in Checkout too
                          ref.read(selectedDeliveryAddress.notifier).state =
                              pincodeAddress;

                          // Save to Hive
                          await ref
                              .read(hiveServiceProvider)
                              .saveSelectedLocationAddress(
                                  address: pincodeAddress);
                          await ref
                              .read(hiveServiceProvider)
                              .saveDefaultDeliveryAddress(
                                  address: pincodeAddress);
                          debugPrint(
                              '✅ Saved pincode location to Hive: $pincode');

                          // Clear cart if location has changed
                          // Check if this is a different location (different lat/lng or first selection)
                          final bool locationChanged = currentAddress == null ||
                              currentAddress.latitude !=
                                  pincodeAddress.latitude ||
                              currentAddress.longitude !=
                                  pincodeAddress.longitude;

                          if (locationChanged) {
                            debugPrint(
                                '🗑️ Location changed to pincode. Clearing cart...');
                            await ref
                                .read(cartControllerProvider.notifier)
                                .clearLocalCart();
                          }

                          // IMPORTANT: Refresh data with new location immediately
                          debugPrint(
                              '🔄 Refreshing shops, products, and categories for new pincode location...');
                          ref
                              .read(shopControllerProvider.notifier)
                              .clearShops();
                          ref.invalidate(shopControllerProvider);
                          ref.invalidate(flashSalesListControllerProvider);
                          ref.invalidate(categoryControllerProvider);

                          ref
                              .read(flashSalesListControllerProvider.notifier)
                              .getFlashSalesList();
                          ref.read(shopControllerProvider.notifier).getShops(
                                page: 1,
                                perPage: 10,
                                isPagination: false,
                              );
                        } else {
                          // For checkout, navigate to add address page to let user complete the address
                          await context.nav.pushNamed(
                            Routes.getAddUpdateAddressViewRouteName(
                                AppConstants.appServiceName),
                            arguments: pincodeAddress, // Pass prefilled address
                          );

                          // After saving address, it will be auto-selected by the add_update_address_layout
                        }
                      },
                    ),
                  ),
                );

                // After pincode entry screen closes, check if location was selected
                if (pincodeResult == true &&
                    widget.isLocationSelection == true) {
                  // Close the modal with success result
                  if (context.mounted) {
                    Navigator.pop(context, true);
                  }
                }
              },
              borderColor: colors(context).primaryColor!,
              buttonTextColor: colors(context).primaryColor!,
            ),
          ],
        ),
      ),
    );
  }
}
