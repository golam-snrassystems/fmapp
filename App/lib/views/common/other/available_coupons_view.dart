import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/views/common/other/layouts/available_coupons_layout.dart';

class AvailableCouponsView extends ConsumerWidget {
  const AvailableCouponsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(S.of(context).availableCoupons),
      ),
      body: const AvailableCouponsLayout(),
    );
  }
}
