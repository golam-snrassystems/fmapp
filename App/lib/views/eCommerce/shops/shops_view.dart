// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:fishmongers/views/eCommerce/shops/layouts/shops_layout.dart';

class EcommerceShopsView extends StatelessWidget {
  final String? cityName;
  const EcommerceShopsView({
    super.key,
    this.cityName,
  });

  @override
  Widget build(BuildContext context) {
    return EcommerceShopsLayout(cityName: cityName);
  }
}
