import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/static_content.dart';
import 'package:fishmongers/generated/l10n.dart';

class TermsAndConditionLayout extends StatelessWidget {
  const TermsAndConditionLayout({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.of(context).termsCondistions),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Html(data: StaticContent.termsAndConditions),
            ],
          ),
        ),
      ),
    );
  }
}
