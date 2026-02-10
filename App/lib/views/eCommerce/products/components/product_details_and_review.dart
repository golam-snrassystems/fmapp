import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:fishmongers/config/app_text_style.dart';
import 'package:fishmongers/config/theme.dart';
import 'package:fishmongers/controllers/eCommerce/shop/shop_controller.dart';
import 'package:fishmongers/generated/l10n.dart';
import 'package:fishmongers/models/eCommerce/common/product_filter_model.dart';
import 'package:fishmongers/models/eCommerce/product/product_details.dart'
    as product_details;
import 'package:fishmongers/models/eCommerce/shop/shop_review.dart';
import 'package:fishmongers/views/eCommerce/products/components/review_card.dart';
import 'package:html/parser.dart' show parse;

import '../../../../utils/is_dark_mode.dart';

class ProductDetailsAndReview extends ConsumerStatefulWidget {
  final product_details.ProductDetails productDetails;
  const ProductDetailsAndReview({super.key, required this.productDetails});

  @override
  ProductDetailsAndReviewState createState() => ProductDetailsAndReviewState();
}

class ProductDetailsAndReviewState
    extends ConsumerState<ProductDetailsAndReview> {
  final ScrollController reviewScrollController = ScrollController();
  bool isProduct = true;
  int page = 1;
  int perPage = 20;
  int? totalReview;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      ref
          .read(shopControllerProvider.notifier)
          .getReviews(
            productFilterModel: ProductFilterModel(
              productVariantId: widget.productDetails.product.id,
              page: page,
              perPage: perPage,
            ),
            isPagination: false,
          )
          .whenComplete(() {
        setState(() {
          totalReview = ref.read(shopControllerProvider.notifier).totalReviews;
        });
      });
    });

    super.initState();
  }

  void productScrollListener() {
    if (reviewScrollController.offset >=
        reviewScrollController.position.maxScrollExtent) {
      if (ref.watch(shopControllerProvider.notifier).review.length <
              ref.watch(shopControllerProvider.notifier).totalReviews! &&
          ref.watch(shopControllerProvider) == false) {
        page++;
        ref.read(shopControllerProvider.notifier).getReviews(
              isPagination: true,
              productFilterModel: ProductFilterModel(
                productVariantId: widget.productDetails.product.id,
                page: page,
                perPage: perPage,
              ),
            );
      }
    }
  }

  @override
  void dispose() {
    reviewScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // padding: EdgeInsets.symmetric(vertical: 8.h),
      color: isDarkMode() ? colors(context).dark : colors(context).light,
      child: Column(
        children: [
          Container(
              color: colors(context).accentColor,
              padding: EdgeInsets.symmetric(vertical: 8.h),
              child: _buildProductInfoRow()),
          // Gap(10.h),
          // Divider(
          //   color: colors(context).accentColor,
          // ),
          // Gap(10.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.h),
            child: tabBarWidgetView(),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfoRow() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: isDarkMode() ? colors(context).dark : colors(context).light,
        borderRadius: BorderRadius.circular(50.r),
      ),
      child: Row(
        children: [
          Flexible(
            flex: 1,
            child: InkWell(
              onTap: () {
                if (!isProduct) {
                  _toggleTab();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.r),
                  color: isProduct
                      ? colors(context).primaryColor
                      : isDarkMode()
                          ? colors(context).dark
                          : colors(context).light,
                  boxShadow: [
                    if (isProduct)
                      const BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.10),
                        offset: Offset(0, 0),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                  ],
                ),
                height: 40.h,
                child: Center(
                  child: Text(
                    S.of(context).aboutProduct,
                    style: isProduct
                        ? AppTextStyle(context).bodyText.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)
                        : AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 14.sp, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
          ),
          Flexible(
            flex: 1,
            child: InkWell(
              onTap: () {
                if (isProduct) {
                  _toggleTab();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(50.r),
                  color: !isProduct
                      ? colors(context).primaryColor
                      : isDarkMode()
                          ? colors(context).dark
                          : colors(context).light,
                  boxShadow: [
                    if (!isProduct)
                      const BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.10),
                        offset: Offset(0, 0),
                        blurRadius: 8,
                        spreadRadius: 0,
                      ),
                  ],
                ),
                height: 40.h,
                child: Center(
                  child: Text(
                    '${S.of(context).review}($totalReview)',
                    style: !isProduct
                        ? AppTextStyle(context).bodyText.copyWith(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white)
                        : AppTextStyle(context).bodyTextSmall.copyWith(
                            fontSize: 14.sp, fontWeight: FontWeight.w400),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget tabBarWidgetView() {
    if (isProduct) {
      return _buildHtmlContentView();
    } else {
      return _buildReviewListWidget();
    }
  }

  Widget _buildHtmlContentView() {
    // Use variant-specific about_product if available, otherwise fallback to product description
    final content =
        widget.productDetails.product.aboutProduct?.isNotEmpty == true
            ? widget.productDetails.product.aboutProduct!
            : widget.productDetails.product.description ?? '';

    // Decode HTML entities if they exist (e.g., &lt;p&gt; becomes <p>)
    String decodedContent = content;
    try {
      // Parse and decode HTML entities
      final document = parse(content);
      decodedContent = document.body?.text ?? content;

      // If the decoded text is the same as original, it means it was already HTML
      // In that case, use the original content
      if (decodedContent == content || content.contains('<')) {
        decodedContent = content;
      } else {
        // If it was entity-encoded, we need to re-parse to get proper HTML
        decodedContent =
            parse(parse(content).body?.text ?? content).body?.innerHtml ??
                content;
      }
    } catch (e) {
      // If parsing fails, use original content
      decodedContent = content;
    }

    // Convert newlines to <br> tags so they display correctly in HTML
    final htmlContent = decodedContent.replaceAll('\n', '<br>');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      child: Html(
        data: htmlContent,
        style: {
          "body": Style(
            margin: Margins.zero,
            padding: HtmlPaddings.zero,
          ),
          "p": Style(
            fontSize: FontSize(15.sp),
            lineHeight: LineHeight(1.42),
            margin: Margins.only(bottom: 8.h),
            padding: HtmlPaddings.zero,
          ),
          "h1": Style(
            fontSize: FontSize(32.sp),
            fontWeight: FontWeight.bold,
            margin: Margins.only(bottom: 10.h, top: 10.h),
          ),
          "h2": Style(
            fontSize: FontSize(24.sp),
            fontWeight: FontWeight.bold,
            margin: Margins.only(bottom: 8.h, top: 8.h),
          ),
          "h3": Style(
            fontSize: FontSize(18.sp),
            fontWeight: FontWeight.bold,
            margin: Margins.only(bottom: 6.h, top: 6.h),
          ),
          "strong": Style(
            fontWeight: FontWeight.bold,
          ),
          "em": Style(
            fontStyle: FontStyle.italic,
          ),
          "u": Style(
            textDecoration: TextDecoration.underline,
          ),
          "ul": Style(
            margin: Margins.only(bottom: 8.h, left: 20.w),
            padding: HtmlPaddings.zero,
          ),
          "ol": Style(
            margin: Margins.only(bottom: 8.h, left: 20.w),
            padding: HtmlPaddings.zero,
          ),
          "li": Style(
            margin: Margins.only(bottom: 4.h),
          ),
        },
      ),
    );
  }

  Widget _buildReviewListWidget() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      child: ref.watch(shopControllerProvider)
          ? SizedBox(
              height: 300.h,
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            )
          : SizedBox(
              height:
                  ref.watch(shopControllerProvider.notifier).review.isNotEmpty
                      ? 400.h
                      : null,
              child: ListView.builder(
                controller: reviewScrollController,
                shrinkWrap: true,
                itemCount:
                    ref.watch(shopControllerProvider.notifier).review.length,
                itemBuilder: ((context, index) {
                  final Review review =
                      ref.watch(shopControllerProvider.notifier).review[index];
                  return ReviewCard(review: review);
                }),
              ),
            ),
    );
  }

  void _toggleTab() {
    setState(() {
      isProduct = !isProduct;
    });
  }
}
