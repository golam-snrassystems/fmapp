// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:fishmongers/views/eCommerce/products/layouts/parent_product_layout.dart';

class ParentProductView extends StatelessWidget {
  final int productId;
  
  const ParentProductView({
    super.key,
    required this.productId,
  });

  @override
  Widget build(BuildContext context) {
    return ParentProductLayout(productId: productId);
  }
}
