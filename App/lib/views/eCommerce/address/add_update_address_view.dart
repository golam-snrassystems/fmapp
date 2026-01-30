// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:fishmongers/models/eCommerce/address/add_address.dart';
import 'package:fishmongers/views/eCommerce/address/layouts/uber_style_address_modal.dart';

class AddUpdateAddressView extends StatelessWidget {
  final AddAddress? address;
  const AddUpdateAddressView({
    super.key,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return UberStyleAddressModal(
      address: address,
    );
  }
}
