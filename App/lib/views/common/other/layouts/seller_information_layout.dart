import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fishmongers/controllers/common/other_controller.dart';

class SellerInformationLayout extends ConsumerWidget {
  const SellerInformationLayout({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sellerInfo = ref.watch(sellerInformationControllerProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Seller Information'),
      ),
      body: sellerInfo.when(
        data: (data) {
          final description = data.data.content.description;

          if (description is! Map) {
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: SingleChildScrollView(
                child: Html(data: description?.toString() ?? ''),
              ),
            );
          }

          final Map<String, dynamic> info = Map<String, dynamic>.from(description);
          final String? imageUrl = info['image_url'];

          return SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.only(
                  left: 12.w, right: 12.w, top: 16.h, bottom: 16.h),
              child: imageUrl != null && imageUrl.isNotEmpty
                  ? Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12.r),
                        child: Image.network(
                          imageUrl,
                          width: double.infinity,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(20.w),
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          loadingProgress.expectedTotalBytes!
                                      : null,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(
                            child: Padding(
                              padding: EdgeInsets.all(20.0),
                              child: Text('Failed to load seller information image'),
                            ),
                          ),
                        ),
                      ),
                    )
                  : Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFFCF9F1),
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                            color: const Color(0xFFD4C4A8), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // ── Logo Section ──────────────────────────────────────
                          Padding(
                            padding: EdgeInsets.fromLTRB(24.w, 28.h, 24.w, 0),
                            child: Column(
                              children: [
                                // Use ColorFiltered to remove white background from PNG
                                ColorFiltered(
                                  colorFilter: const ColorFilter.matrix(<double>[
                                    1, 0, 0, 0, 0,
                                    0, 1, 0, 0, 0,
                                    0, 0, 1, 0, 0,
                                    -10, -10, -10, 15,
                                    255, // makes white transparent
                                  ]),
                                  child: Image.asset(
                                    'assets/png/fssai_logo.png',
                                    height: 70.h,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) =>
                                        _FssaiFallbackLogo(),
                                  ),
                                ),
                                SizedBox(height: 14.h),
                                Container(
                                  height: 1.5,
                                  color: const Color(0xFF2C4A8C),
                                ),
                                SizedBox(height: 20.h),
                              ],
                            ),
                          ),

                          // ── Table ─────────────────────────────────────────────
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12.w),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4.r),
                              child: Table(
                                columnWidths: const {
                                  0: IntrinsicColumnWidth(),
                                  1: FlexColumnWidth(),
                                },
                                border: TableBorder.all(
                                  color: const Color(0xFF34445C),
                                  width: 1,
                                ),
                                children: [
                                  // GSTIN header row
                                  TableRow(
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF34445C),
                                    ),
                                    children: [
                                      _headerCell('GSTIN'),
                                      _headerCell(info['gstin'] ?? 'N/A'),
                                    ],
                                  ),
                                  // Data rows
                                  _dataRow('Seller Name', info['name'] ?? 'N/A'),
                                  _dataRow('Address', info['address'] ?? 'N/A'),
                                  _dataRow('FSSAI', info['fssai_no'] ?? 'N/A'),
                                  _dataRow(
                                    'Grievance Officer',
                                    info['grievance_officer'] ?? 'N/A',
                                    valueBold: true,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // ── Wave Footer ───────────────────────────────────────
                          SizedBox(height: 16.h),
                          ClipRRect(
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(12.r),
                              bottomRight: Radius.circular(12.r),
                            ),
                            child: SizedBox(
                              height: 90.h,
                              width: double.infinity,
                              child: CustomPaint(
                                painter: _WavePainter(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text(error.toString())),
      ),
    );
  }

  static Widget _headerCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  static TableRow _dataRow(String label, String value, {bool valueBold = false}) {
    return TableRow(
      decoration: const BoxDecoration(color: Colors.white),
      children: [
        // Label cell
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: const BoxDecoration(
            color: Color(0xFFF5F0E8),
            border: Border(
              right: BorderSide(color: Color(0xFF34445C), width: 1),
            ),
          ),
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: Color(0xFF34445C),
            ),
          ),
        ),
        // Value cell
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: valueBold ? FontWeight.w700 : FontWeight.w400,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Fallback logo widget ───────────────────────────────────────────────────────
class _FssaiFallbackLogo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'fssai',
          style: TextStyle(
            fontSize: 48.sp,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF2C4A8C),
            fontStyle: FontStyle.italic,
            fontFamily: 'serif',
          ),
        ),
        // Decorative leaf dot on the 'i'
        Padding(
          padding: EdgeInsets.only(bottom: 10.h, left: 2.w),
          child: Container(
            width: 8.w,
            height: 8.w,
            decoration: const BoxDecoration(
              color: Color(0xFFE8893A),
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Wave CustomPainter ────────────────────────────────────────────────────────
class _WavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Background fade
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [const Color(0xFFF5F0E8), const Color(0xFFEDE8DC)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgPaint);

    // ── Beige/tan wave (subtle, stays near top half) ──────────────────────
    final beigeWave = Path()
      ..moveTo(0, h * 0.40)
      ..cubicTo(w * 0.30, h * 0.15, w * 0.60, h * 0.60, w, h * 0.35)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      beigeWave,
      Paint()..color = const Color(0xFFB8A98A).withOpacity(0.45),
    );

    // ── Navy wave (mid layer, sweeps across center) ───────────────────────
    final navyWave = Path()
      ..moveTo(0, h * 0.58)
      ..cubicTo(w * 0.28, h * 0.32, w * 0.62, h * 0.78, w, h * 0.50)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      navyWave,
      Paint()..color = const Color(0xFF34445C).withOpacity(0.92),
    );

    // ── Orange wave (dominant bottom stripe) ─────────────────────────────
    final orangeWave = Path()
      ..moveTo(0, h * 0.76)
      ..cubicTo(w * 0.22, h * 0.52, w * 0.68, h * 0.95, w, h * 0.70)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      orangeWave,
      Paint()..color = const Color(0xFFE98C3F).withOpacity(0.95),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}