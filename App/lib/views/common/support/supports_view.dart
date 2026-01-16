import 'package:flutter/material.dart';
import 'package:fishmongers/views/common/support/layouts/support_layout.dart';

class SupportView extends StatelessWidget {
  final int? orderId;
  final String? orderCode;
  const SupportView({super.key, this.orderId, this.orderCode});

  @override
  Widget build(BuildContext context) {
    return SupportLayout(orderId: orderId, orderCode: orderCode);
  }
}
