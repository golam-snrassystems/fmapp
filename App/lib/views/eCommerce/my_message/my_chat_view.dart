import 'package:flutter/material.dart';
import 'package:fishmongers/views/eCommerce/my_message/layouts/my_chat_layout.dart';
import 'package:fishmongers/models/eCommerce/shop_message_model/shop.dart';

class MyChatView extends StatelessWidget {
  final Shop shop;
  const MyChatView({super.key , required this.shop});

  @override
  Widget build(BuildContext context) {
    return MyChatLayout( shop: shop,);
  }
}
