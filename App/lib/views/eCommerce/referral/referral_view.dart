import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/views/eCommerce/referral/layouts/referral_layout.dart';

class ReferralView extends ConsumerWidget {
  const ReferralView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Referral'),
      ),
      body: const ReferralLayout(),
    );
  }
}
