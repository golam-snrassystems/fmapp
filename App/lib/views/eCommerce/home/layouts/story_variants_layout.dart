import 'package:fishmongers/models/eCommerce/dashboard/story.dart';
import 'package:fishmongers/utils/context_less_navigation.dart';
import 'package:fishmongers/views/eCommerce/home/components/popular_product_card.dart';
import 'package:fishmongers/config/app_constants.dart';
import 'package:fishmongers/routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StoryVariantsLayout extends StatelessWidget {
  final Story story;

  const StoryVariantsLayout({super.key, required this.story});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(story.title),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: EdgeInsets.all(16.w),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          // Adjust childAspectRatio based on PopularProductCard design (similar to flash sale)
          childAspectRatio: 0.70,
          crossAxisCount: 2,
          mainAxisSpacing: 16.h,
          crossAxisSpacing: 16.w,
        ),
        itemCount: story.variants.length,
        itemBuilder: (context, index) {
          final variant = story.variants[index];

          return PopularProductCard(
            variant: variant,
            onTap: () {
              // Navigate to parent product page
              context.nav.pushNamed(
                Routes.getParentProductViewRouteName(
                    AppConstants.appServiceName),
                arguments: variant.productId,
              );
            },
            hideCartButton: true,
          );
        },
      ),
    );
  }
}
