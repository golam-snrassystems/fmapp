import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/common/other_controller.dart';

class TermsAndConditionLayout extends ConsumerWidget {
  const TermsAndConditionLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final termsAndConditions = ref.watch(termsAndConditionsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).termsCondistions),
      ),
      body: termsAndConditions.when(
        data: (data) => Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Html(data: data.data.content.description),
              ],
            ),
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(error.toString())),
      ),
    );
  }
}
