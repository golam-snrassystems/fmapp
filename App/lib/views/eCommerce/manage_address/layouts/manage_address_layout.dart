import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/components/ecommerce/custom_transparent_button.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/routes.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/views/eCommerce/checkout/components/address_card.dart';
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';

class ManageAddressLayout extends ConsumerStatefulWidget {
  const ManageAddressLayout({super.key});

  @override
  ConsumerState<ManageAddressLayout> createState() =>
      _ManageAddressLayoutState();
}

class _ManageAddressLayoutState extends ConsumerState<ManageAddressLayout> {
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref.read(addressControllerProvider.notifier).getAddress();
    });
    super.initState();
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: colors(context).accentColor,
        appBar: AppBar(
          title: Text(S.of(context).manageAddress),
          surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        bottomNavigationBar: _buildBottomNavigationWidget(context: context),
        body: Column(
          children: [
            Divider(
              thickness: 10,
              color: colors(context).accentColor,
            ),
            Expanded(
              child: ref.watch(addressControllerProvider)
                  ? const Center(
                      child: CircularProgressIndicator(),
                    )
                  : Builder(
                      builder: (context) {
                        // Filter out temporary "current_location" addresses
                        final allAddresses = ref
                            .watch(addressControllerProvider.notifier)
                            .addressList;
                        final savedAddresses = allAddresses.toList();

                        final selectedAddress =
                            ref.watch(selectedDeliveryAddress);

                        // Check if current location is selected (either null ID or type 'current_location')
                        final isCurrentLocationSelected =
                            selectedAddress != null &&
                                (selectedAddress.addressType ==
                                        'current_location' ||
                                    selectedAddress.addressId == null);

                        // Check if a saved address is selected
                        final selectedAddressId = selectedAddress?.addressId;

                        return Column(
                          children: [
                            // 1. Show Current Location Selection if active
                            if (isCurrentLocationSelected)
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 20.w, vertical: 10.h),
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
                                      address: selectedAddress,
                                      isSelected: true,
                                      showEditButton: false,
                                      // Using a distinct color specifically for current location if needed,
                                      // simply relying on isSelected styling is consistent.
                                    ),
                                    Divider(height: 30.h),
                                  ],
                                ),
                              ),

                            // 2. Title for Saved Addresses
                            if (savedAddresses.isNotEmpty)
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 20.w, vertical: 5.h),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Saved Addresses',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.bold,
                                      color: colors(context).bodyTextColor,
                                    ),
                                  ),
                                ),
                              ),

                            // 3. List of Saved Addresses
                            Expanded(
                              child: savedAddresses.isEmpty &&
                                      !isCurrentLocationSelected
                                  ? Center(
                                      child: Padding(
                                        padding: EdgeInsets.all(32.w),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.location_off,
                                              size: 64.sp,
                                              color: colors(context)
                                                  .bodyTextSmallColor
                                                  ?.withValues(alpha: 0.5),
                                            ),
                                            SizedBox(height: 16.h),
                                            Text(
                                              'No saved addresses',
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                fontWeight: FontWeight.w600,
                                                color: colors(context)
                                                    .bodyTextColor,
                                              ),
                                            ),
                                            SizedBox(height: 8.h),
                                            Text(
                                              'Add a new address to get started',
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                color: colors(context)
                                                    .bodyTextSmallColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: savedAddresses.length,
                                      itemBuilder: ((context, index) {
                                        final AddAddress address =
                                            savedAddresses[index];
                                        final bool isSelected =
                                            selectedAddressId ==
                                                address.addressId;

                                        return Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 20.w, vertical: 5.h),
                                          child: AddressCard(
                                            cardColor: GlobalFunction
                                                .getContainerColor(),
                                            showEditButton: true,
                                            onDelete: () => _handleDeleteTap(
                                                context, address),
                                            onTap: () async {
                                              // Update selected address on tap
                                              ref
                                                  .read(selectedDeliveryAddress
                                                      .notifier)
                                                  .state = address;

                                              // CRITICAL: Also update location address for filtering
                                              ref
                                                  .read(selectedLocationAddress
                                                      .notifier)
                                                  .state = address;

                                              // Save to Hive
                                              await ref
                                                  .read(hiveServiceProvider)
                                                  .saveDefaultDeliveryAddress(
                                                      address: address);
                                              await ref
                                                  .read(hiveServiceProvider)
                                                  .saveSelectedLocationAddress(
                                                      address: address);
                                              await ref
                                                  .read(hiveServiceProvider)
                                                  .setLastSelectedAddressId(
                                                      address.addressId);

                                              debugPrint(
                                                  '✅ Address selected: ${address.addressLine} (ID: ${address.addressId})');

                                              // Navigate back to previous screen
                                              if (context.mounted) {
                                                context.nav.pop();
                                              }
                                            },
                                            editTap: () {
                                              context.nav.pushNamed(
                                                  Routes
                                                      .getAddUpdateAddressViewRouteName(
                                                          AppConstants
                                                              .appServiceName),
                                                  arguments: address);
                                            },
                                            onSetDefault: () async {
                                              // Set as default address
                                              await ref
                                                  .read(
                                                      addressControllerProvider
                                                          .notifier)
                                                  .updateAddress(
                                                      addAddress:
                                                          address.copyWith(
                                                              isDefault: true));

                                              // Refresh the list
                                              ref
                                                  .read(
                                                      addressControllerProvider
                                                          .notifier)
                                                  .getAddress();
                                            },
                                            address: address,
                                            isSelected: isSelected,
                                          ),
                                        );
                                      }),
                                    ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ));
  }

  Widget _buildBottomNavigationWidget({required BuildContext context}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 14),
      height: 86.h,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: GlobalFunction.getContainerColor(),
            width: 2.0,
          ),
        ),
      ),
      child: CustomTransparentButton(
        buttonText: S.of(context).addNew,
        onTap: () {
          context.nav.pushNamed(Routes.getAddUpdateAddressViewRouteName(
              AppConstants.appServiceName));
        },
        borderColor: colors(context).primaryColor,
        buttonTextColor: colors(context).primaryColor,
      ),
    );
  }
}
