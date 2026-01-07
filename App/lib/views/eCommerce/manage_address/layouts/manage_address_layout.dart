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
                        final savedAddresses = allAddresses
                            .where((addr) => addr.addressType != 'current_location')
                            .toList();
                        
                        // Show "No saved addresses" if empty
                        if (savedAddresses.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: EdgeInsets.all(32.w),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.location_off,
                                    size: 64.sp,
                                    color: colors(context).bodyTextSmallColor?.withValues(alpha: 0.5),
                                  ),
                                  SizedBox(height: 16.h),
                                  Text(
                                    'No saved addresses',
                                    style: TextStyle(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w600,
                                      color: colors(context).bodyTextColor,
                                    ),
                                  ),
                                  SizedBox(height: 8.h),
                                  Text(
                                    'Add a new address to get started',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: colors(context).bodyTextSmallColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        
                        return ListView.builder(
                          itemCount: savedAddresses.length,
                          itemBuilder: ((context, index) {
                            final AddAddress address = savedAddresses[index];
                            return Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20.w, vertical: 5.h),
                              child: AddressCard(
                                cardColor: GlobalFunction.getContainerColor(),
                                showEditButton: true,
                                onTap: () {
                                  // context.nav.pushNamed(
                                  //     Routes.getAddUpdateAddressViewRouteName(
                                  //         AppConstants.appServiceName),
                                  //     arguments: address);
                                },
                                editTap: () {
                                  context.nav.pushNamed(
                                      Routes.getAddUpdateAddressViewRouteName(
                                          AppConstants.appServiceName),
                                      arguments: address);
                                },
                                address: address,
                              ),
                            );
                          }),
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
