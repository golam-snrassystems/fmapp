import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/static_content.dart';
import 'package:fishmongers/generated/l10n.dart';

class RefundPolicyLayout extends ConsumerWidget {
  const RefundPolicyLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).refundPolicy),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Html(data: StaticContent.refundPolicy),
            ],
          ),
        ),
      ),
    );
  }
}
