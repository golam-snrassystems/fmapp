import 'package:flutter/material.dart';

class ActiveOrdersBubbleWidget extends StatelessWidget {
  const ActiveOrdersBubbleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // Return empty since CartBubbleWidget now handles both unified in one scroll
    return const SizedBox.shrink();
  }
}
