import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/components/ecommerce/unified_bubble_widget.dart';

class CartBubbleWidget extends ConsumerStatefulWidget {
  const CartBubbleWidget({super.key});

  @override
  ConsumerState<CartBubbleWidget> createState() => _CartBubbleWidgetState();
}

class _CartBubbleWidgetState extends ConsumerState<CartBubbleWidget> {
  @override
  Widget build(BuildContext context) {
    return const UnifiedBubbleWidget();
  }
}
