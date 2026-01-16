// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:fishmongers/controllers/misc/misc_controller.dart';
import 'package:fishmongers/services/common/hive_service_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:gap/gap.dart';
import 'package:geocoding/geocoding.dart';
import 'package:fishmongers/components/ecommerce/custom_button.dart';
import 'package:fishmongers/components/ecommerce/custom_text_field.dart';
import 'package:fishmongers/config/app_color.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/common/master_controller.dart';
import 'package:fishmongers/controllers/eCommerce/address/address_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/utils/global_function.dart';
import 'package:fishmongers/components/ecommerce/map_location_picker.dart';

class AddUpdateAddressLayout extends ConsumerStatefulWidget {
  final AddAddress? address;
  const AddUpdateAddressLayout({
    super.key,
    required this.address,
  });

  @override
  ConsumerState<AddUpdateAddressLayout> createState() =>
      _AddUpdateAddressLayoutState();
}

class _AddUpdateAddressLayoutState
    extends ConsumerState<AddUpdateAddressLayout> {
  final GlobalKey<FormBuilderState> _formkey = GlobalKey<FormBuilderState>();

  final TextEditingController nameControler = TextEditingController();

  final TextEditingController phoneNumController = TextEditingController();

  final TextEditingController areaController = TextEditingController();

  final TextEditingController flatNumController = TextEditingController();

  final TextEditingController postalCodeController = TextEditingController();

  final TextEditingController addressLine1Controller = TextEditingController();

  final TextEditingController addressLine2Controller = TextEditingController();

  int activeIndex = 0;

  List<String> addressTags = ['Home', 'Office', 'other'];
  String addressTag = '';

  final List<FocusNode> fNodes = [
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode(),
    FocusNode()
  ];
  bool isDefaultAddress = false;
  String? latitude;
  String? longitude;
  bool isLoadingLocation = false;

  @override
  void initState() {
    super.initState();

    if (widget.address != null) {
      nameControler.text = widget.address!.name;
      phoneNumController.text = widget.address!.phone;
      areaController.text = widget.address!.area ?? '';
      flatNumController.text = widget.address!.flatNo ?? '';
      postalCodeController.text = widget.address!.postCode ?? '';
      addressLine1Controller.text = widget.address!.addressLine;
      addressLine2Controller.text = widget.address!.addressLine2 ?? '';
      addressTag = widget.address!.addressType;
      isDefaultAddress = widget.address!.isDefault;
      activeIndex = addressTags.indexOf(widget.address!.addressType);
      latitude = widget.address!.latitude;
      longitude = widget.address!.longitude;
    } else {
      addressTag = addressTags.first;
    }
  }

  @override
  void dispose() {
    nameControler.dispose();
    phoneNumController.dispose();
    areaController.dispose();
    flatNumController.dispose();
    postalCodeController.dispose();
    addressLine1Controller.dispose();
    addressLine2Controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final materModelData =
        ref.watch(masterControllerProvider.notifier).materModel.data;
    final isPhoneRequired = materModelData.phoneRequired;
    int? phoneMinLength = materModelData.phoneMinLength;
    int? phoneMaxLength = materModelData.phoneMaxLength;
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(S.of(context).addNewAddress),
          surfaceTintColor: Theme.of(context).scaffoldBackgroundColor,
        ),
        body: FormBuilder(
          key: _formkey,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 14.w,
            ),
            child: SingleChildScrollView(
              child: AnimationLimiter(
                child: Column(
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 375),
                    childAnimationBuilder: (widget) => SlideAnimation(
                        horizontalOffset: 50.0,
                        child: FadeInAnimation(
                          child: widget,
                        )),
                    children: [
                      SizedBox(height: 10.h),
                      CustomTextFormField(
                        name: S.of(context).name,
                        hintText: S.of(context).name,
                        textInputType: TextInputType.text,
                        controller: nameControler,
                        focusNode: fNodes[0],
                        textInputAction: TextInputAction.next,
                        validator: (value) => GlobalFunction.commonValidator(
                          context: context,
                          value: value!,
                          hintText: S.of(context).name,
                        ),
                      ),
                      Gap(14.h),
                      CustomTextFormField(
                        name: S.of(context).phone,
                        hintText: S.of(context).phone,
                        textInputType: TextInputType.number,
                        controller: phoneNumController,
                        focusNode: fNodes[1],
                        textInputAction: TextInputAction.next,
                        validator: (value) => GlobalFunction.phoneValidator(
                          isPhoneRequired: isPhoneRequired,
                          context: context,
                          value: value!,
                          hintText: S.of(context).phone,
                          minLength: phoneMinLength,
                          maxLength: phoneMaxLength,
                        ),
                      ),
                      Gap(14.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            flex: 1,
                            child: CustomTextFormField(
                              name: S.of(context).area,
                              hintText: S.of(context).area,
                              textInputType: TextInputType.text,
                              controller: areaController,
                              focusNode: fNodes[2],
                              textInputAction: TextInputAction.next,
                              validator: (value) => null,
                              //     GlobalFunction.commonValidator(
                              //   context: context,
                              //   value: value!,
                              //   hintText: S.of(context).area,
                              // ),
                            ),
                          ),
                          Gap(5.w),
                          Flexible(
                            flex: 1,
                            child: CustomTextFormField(
                              name: S.of(context).flat,
                              hintText: S.of(context).flat,
                              textInputType: TextInputType.text,
                              controller: flatNumController,
                              focusNode: fNodes[3],
                              textInputAction: TextInputAction.next,
                              validator: (value) => null,
                              //     GlobalFunction.commonValidator(
                              //   context: context,
                              //   value: value!,
                              //   hintText: 'A3',
                              // ),
                            ),
                          ),
                          Gap(5.w),
                          Flexible(
                            flex: 1,
                            child: CustomTextFormField(
                              name: S.of(context).postalCode,
                              hintText: '1200',
                              textInputType: TextInputType.text,
                              controller: postalCodeController,
                              focusNode: fNodes[4],
                              textInputAction: TextInputAction.next,
                              validator: (value) => null,
                              //     GlobalFunction.commonValidator(
                              //   context: context,
                              //   value: value!,
                              //   hintText: S.of(context).postalCode,
                              // ),
                            ),
                          ),
                        ],
                      ),
                      Gap(14.h),
                      CustomTextFormField(
                        name: S.of(context).addressLine1,
                        hintText: S.of(context).addressLine1,
                        textInputType: TextInputType.text,
                        controller: addressLine1Controller,
                        focusNode: fNodes[5],
                        textInputAction: TextInputAction.next,
                        validator: (value) => GlobalFunction.commonValidator(
                          context: context,
                          value: value!,
                          hintText: S.of(context).addressLine1,
                        ),
                      ),
                      Gap(14.h),
                      CustomTextFormField(
                        name: S.of(context).addressLine2,
                        hintText: S.of(context).addressLine2,
                        textInputType: TextInputType.text,
                        controller: addressLine2Controller,
                        textInputAction: TextInputAction.next,
                        validator: (value) => null,
                        // GlobalFunction.commonValidator(
                        //   context: context,
                        //   value: value!,
                        //   hintText: S.of(context).addressLine2,
                        // ),
                      ),
                      Gap(14.h),
                      buildGeocodeButton(),
                      Gap(14.h),
                      buildLocationSection(),
                      Gap(14.h),
                      buildAddressTag(),
                      Gap(14.h),
                      Row(
                        children: [
                          Checkbox(
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            activeColor: colors(context).primaryColor,
                            value: isDefaultAddress,
                            onChanged: (defult) {
                              setState(() {
                                isDefaultAddress = defult!;
                              });
                            },
                          ),
                          Text(S.of(context).makeItDefault,
                              style: AppTextStyle(context).bodyTextSmall),
                          const Spacer(),
                          widget.address?.addressId != null
                              ? TextButton(
                                  onPressed: () {
                                    ref
                                        .read(
                                            addressControllerProvider.notifier)
                                        .deleteAddress(
                                          addressId:
                                              widget.address?.addressId ?? 0,
                                        )
                                        .then((response) {
                                      if (response.isSuccess) {
                                        GlobalFunction.showCustomSnackbar(
                                            message: response.message,
                                            isSuccess: response.isSuccess);
                                        ref
                                            .read(addressControllerProvider
                                                .notifier)
                                            .getAddress();
                                        context.nav.pop();
                                      }
                                    });
                                  },
                                  child: Text(
                                    S.of(context).deleteThis,
                                    style: AppTextStyle(context)
                                        .bodyText
                                        .copyWith(color: EcommerceAppColor.red),
                                  ),
                                )
                              : const SizedBox()
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SizedBox(
          height: 85.h,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20),
            child: ref.watch(addressControllerProvider)
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : CustomButton(
                    buttonText: S.of(context).save,
                    onPressed: () {
                      if (_formkey.currentState!.validate()) {
                        // Validate location is set
                        if (latitude == null || longitude == null) {
                          GlobalFunction.showCustomSnackbar(
                            message:
                                'Please select location on map or search your address',
                            isSuccess: false,
                          );
                          return;
                        }

                        final AddAddress address = AddAddress(
                          addressId: widget.address?.addressId,
                          name: nameControler.text,
                          phone: phoneNumController.text,
                          area: areaController.text,
                          flatNo: flatNumController.text,
                          postCode: postalCodeController.text,
                          addressLine: addressLine1Controller.text,
                          addressLine2: addressLine2Controller.text,
                          addressType: addressTag,
                          latitude: latitude,
                          longitude: longitude,
                          isDefault: isDefaultAddress,
                          pincode: widget.address
                              ?.pincode, // Preserve pincode from pre-filled data
                        );
                        if (widget.address != null &&
                            widget.address!.addressId != null) {
                          ref
                              .read(addressControllerProvider.notifier)
                              .updateAddress(addAddress: address)
                              .then((response) {
                            if (response.isSuccess) {
                              GlobalFunction.showCustomSnackbar(
                                  message: response.message,
                                  isSuccess: response.isSuccess);
                              ref
                                  .read(addressControllerProvider.notifier)
                                  .getAddress();
                              context.nav.pop();
                            }
                          }).catchError((error) {
                            debugPrint('❌ Error updating address: $error');
                            GlobalFunction.showCustomSnackbar(
                                message: 'Failed to update address: $error',
                                isSuccess: false);
                          });
                        } else {
                          ref
                              .read(addressControllerProvider.notifier)
                              .addAddress(addAddress: address)
                              .then((response) async {
                            if (response.isSuccess) {
                              GlobalFunction.showCustomSnackbar(
                                  message: response.message,
                                  isSuccess: response.isSuccess);

                              debugPrint(
                                  '🔄 Refreshing address list after creation...');

                              // Refresh address list to get the newly created address with ID
                              await ref
                                  .read(addressControllerProvider.notifier)
                                  .getAddress();

                              // Find and select the newly created address
                              final addressList = ref
                                  .read(addressControllerProvider.notifier)
                                  .addressList;
                              debugPrint(
                                  '📍 Total addresses after refresh: ${addressList.length}');

                              if (addressList.isNotEmpty) {
                                // Find the address by matching the name, phone, and address line
                                AddAddress? newAddress;
                                try {
                                  newAddress = addressList.firstWhere(
                                    (addr) =>
                                        addr.name == address.name &&
                                        addr.addressLine ==
                                            address.addressLine &&
                                        addr.phone == address.phone,
                                  );
                                  debugPrint(
                                      '✅ Found newly created address by matching fields: ID=${newAddress.addressId}');
                                } catch (e) {
                                  // If not found by fields, get the first address (newest)
                                  newAddress = addressList.first;
                                  debugPrint(
                                      '⚠️ Could not find by fields, using first address: ID=${newAddress.addressId}');
                                }

                                if (newAddress.addressId != null) {
                                  // Set as selected delivery address for checkout
                                  ref
                                      .read(selectedDeliveryAddress.notifier)
                                      .state = newAddress;
                                  debugPrint(
                                      '✅ Set as selected delivery address: ${newAddress.addressId}');

                                  // Also save to Hive for persistence
                                  await ref
                                      .read(hiveServiceProvider)
                                      .saveDefaultDeliveryAddress(
                                          address: newAddress);
                                  await ref
                                      .read(hiveServiceProvider)
                                      .setLastSelectedAddressId(
                                          newAddress.addressId!);
                                  debugPrint(
                                      '✅ Saved to Hive: ID=${newAddress.addressId}');
                                }
                              }

                              context.nav.pop();
                            } else {
                              GlobalFunction.showCustomSnackbar(
                                  message: response.message, isSuccess: false);
                            }
                          }).catchError((error) {
                            debugPrint('❌ Error adding address: $error');
                            GlobalFunction.showCustomSnackbar(
                                message: 'Failed to save address: $error',
                                isSuccess: false);
                          });
                        }
                      }
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _geocodeAddress() async {
    // Build full address string from fields
    final addressParts = <String>[
      addressLine1Controller.text.trim(),
      addressLine2Controller.text.trim(),
      areaController.text.trim(),
      postalCodeController.text.trim(),
    ].where((part) => part.isNotEmpty).toList();

    if (addressParts.isEmpty) {
      GlobalFunction.showCustomSnackbar(
        message: 'Please enter at least Address Line 1',
        isSuccess: false,
      );
      return;
    }

    setState(() {
      isLoadingLocation = true;
    });

    try {
      final fullAddress = addressParts.join(', ');
      debugPrint('🔍 Geocoding address: $fullAddress');

      List<Location> locations = await locationFromAddress(fullAddress);

      if (locations.isNotEmpty) {
        final location = locations.first;

        setState(() {
          latitude = location.latitude.toString();
          longitude = location.longitude.toString();
          isLoadingLocation = false;
        });

        GlobalFunction.showCustomSnackbar(
          message: 'Location found! You can now open map to verify.',
          isSuccess: true,
        );
      } else {
        setState(() {
          isLoadingLocation = false;
        });
        GlobalFunction.showCustomSnackbar(
          message: 'Could not find location. Please use map to select.',
          isSuccess: false,
        );
      }
    } catch (e) {
      debugPrint('❌ Geocoding error: $e');
      setState(() {
        isLoadingLocation = false;
      });
      GlobalFunction.showCustomSnackbar(
        message: 'Could not find location. Please use map to select.',
        isSuccess: false,
      );
    }
  }

  Widget buildGeocodeButton() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: colors(context).primaryColor?.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(
          color: colors(context).primaryColor ?? EcommerceAppColor.primary,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.search_rounded,
            color: colors(context).primaryColor,
            size: 20.sp,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              'Search this address on map',
              style: AppTextStyle(context).bodyTextSmall.copyWith(
                    color: colors(context).primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ),
          if (isLoadingLocation)
            SizedBox(
              width: 16.w,
              height: 16.h,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  colors(context).primaryColor ?? EcommerceAppColor.primary,
                ),
              ),
            )
          else
            ElevatedButton(
              onPressed: _geocodeAddress,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors(context).primaryColor,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              ),
              child: Text(
                'Find',
                style: AppTextStyle(context).bodyTextSmall.copyWith(
                      color: Colors.white,
                    ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _openMapPicker() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (context) => MapLocationPicker(
          initialLatitude: latitude != null ? double.tryParse(latitude!) : null,
          initialLongitude:
              longitude != null ? double.tryParse(longitude!) : null,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        latitude = result['latitude'].toString();
        longitude = result['longitude'].toString();

        // Auto-fill address fields from geocoded location (always update)
        final String street = result['street'] ?? '';
        final String subLocality = result['subLocality'] ?? '';
        final String locality = result['locality'] ?? '';
        final String postalCode = result['postalCode'] ?? '';
        final String subThoroughfare = result['subThoroughfare'] ?? '';
        final String thoroughfare = result['thoroughfare'] ?? '';

        // Update area with subLocality or locality, OR the place name if available (from search)
        // If 'name' is available (from search), use it as the primary candidate for Area
        if (result['name'] != null && result['name'].toString().isNotEmpty) {
          areaController.text = result['name'];
        } else {
          areaController.text = subLocality.isNotEmpty ? subLocality : locality;
        }

        // Update postal code
        if (postalCode.isNotEmpty) {
          postalCodeController.text = postalCode;
        }

        // Update address line 1 with full address string from map picker
        if (result['address'] != null &&
            result['address'].toString().isNotEmpty) {
          addressLine1Controller.text = result['address'];
        } else {
          // Fallback to previous logic if address string is missing
          final addressLine1Parts = <String>[];
          if (subThoroughfare.isNotEmpty) {
            addressLine1Parts.add(subThoroughfare);
          }
          if (thoroughfare.isNotEmpty) addressLine1Parts.add(thoroughfare);
          if (street.isNotEmpty && addressLine1Parts.isEmpty) {
            addressLine1Parts.add(street);
          }
          if (addressLine1Parts.isNotEmpty) {
            addressLine1Controller.text = addressLine1Parts.join(', ');
          }
        }

        // Update address line 2 - keep empty as requested
        addressLine2Controller.text = '';
      });

      // Unfocus any focused field and validate form after updating controllers
      FocusScope.of(context).unfocus();

      // Trigger form validation to update state
      Future.delayed(const Duration(milliseconds: 100), () {
        _formkey.currentState?.validate();
      });

      GlobalFunction.showCustomSnackbar(
        message: 'Location and address fields updated',
        isSuccess: true,
      );
    }
  }

  Widget buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Delivery Location',
          style: AppTextStyle(context)
              .bodyText
              .copyWith(fontWeight: FontWeight.w500),
        ),
        Gap(12.h),
        Container(
          padding: EdgeInsets.all(12.w),
          decoration: BoxDecoration(
            border: Border.all(
              color: colors(context).bodyTextColor!.withOpacity(0.3),
            ),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (latitude != null && longitude != null) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on,
                      color: colors(context).primaryColor,
                      size: 20.sp,
                    ),
                    Gap(8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (areaController.text.isNotEmpty)
                            Text(
                              areaController.text,
                              style: AppTextStyle(context)
                                  .bodyTextSmall
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                          if (flatNumController.text.isNotEmpty)
                            Text(
                              flatNumController.text,
                              style: AppTextStyle(context).bodyTextSmall,
                            ),
                          Text(
                            addressLine1Controller.text.isNotEmpty
                                ? addressLine1Controller.text
                                : 'Lat: ${double.parse(latitude!).toStringAsFixed(6)}, Long: ${double.parse(longitude!).toStringAsFixed(6)}',
                            style: AppTextStyle(context).bodyTextSmall,
                          ),
                          if (addressLine2Controller.text.isNotEmpty)
                            Text(
                              addressLine2Controller.text,
                              style: AppTextStyle(context).bodyTextSmall,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                Gap(8.h),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _openMapPicker,
                  icon: Icon(
                    Icons.map,
                    size: 20.sp,
                  ),
                  label: Text(
                    latitude == null
                        ? 'Select Location on Map'
                        : 'Change Location',
                    style: AppTextStyle(context).bodyTextSmall,
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              if (latitude == null || longitude == null) ...[
                Gap(8.h),
                Text(
                  '⚠️ Location is required for delivery radius filtering',
                  style: AppTextStyle(context).bodyTextSmall.copyWith(
                        color: Colors.orange,
                        fontSize: 11.sp,
                      ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget buildAddressTag() {
    final textStyle = AppTextStyle(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.of(context).addressTag,
          style: AppTextStyle(context)
              .bodyTextSmall
              .copyWith(fontWeight: FontWeight.w500),
        ),
        Gap(14.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: addressTags.asMap().entries.map(
            (entry) {
              int index = entry.key;
              String tag = entry.value;
              return InkWell(
                borderRadius: BorderRadius.circular(8.sp),
                onTap: () {
                  setState(() {
                    activeIndex = index;
                    addressTag = tag;
                  });
                },
                child: Container(
                  height: 50.h,
                  width: 110.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.sp),
                    border: Border.all(
                      color: activeIndex == index
                          ? colors(context).primaryColor ??
                              EcommerceAppColor.primary
                          : colors(context).bodyTextColor!.withOpacity(0.5),
                    ),
                  ),
                  child: Center(
                    child: Text(
                      getTagTranslation(tag: tag),
                      style: textStyle.bodyTextSmall.copyWith(
                          color: activeIndex == index
                              ? colors(context).primaryColor ??
                                  EcommerceAppColor.primary
                              : colors(context).bodyTextColor,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  String getTagTranslation({required String tag}) {
    switch (tag.toUpperCase()) {
      case 'HOME':
        return S.of(ContextLess.context).home;
      case 'OFFICE':
        return S.of(ContextLess.context).office;
      default:
        return S.of(ContextLess.context).other;
    }
  }
}
