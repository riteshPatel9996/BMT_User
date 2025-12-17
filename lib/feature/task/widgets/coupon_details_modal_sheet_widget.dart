import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CouponDetailsModalSheet extends StatefulWidget {
  final CouponModel coupon;
  
  const CouponDetailsModalSheet({
    required this.coupon,
    super.key,
  });

  @override
  State<CouponDetailsModalSheet> createState() => _CouponDetailsModalSheetState();
}

class _CouponDetailsModalSheetState extends State<CouponDetailsModalSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    // Calculate content height based on text length
    final contentHeight = _calculateContentHeight(context);
    final screenHeight = MediaQuery.of(context).size.height;
    final availableHeight = screenHeight - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom;
    
    // Calculate initial size based on content height
    double initialSize;
    if (contentHeight < availableHeight * 0.4) {
      initialSize = 0.4; // Small content
    } else if (contentHeight < availableHeight * 0.6) {
      initialSize = 0.5; // Medium content
    } else if (contentHeight < availableHeight * 0.8) {
      initialSize = 0.7; // Large content
    } else {
      initialSize = 0.8; // Very large content
    }

    // Adjust for keyboard visibility
    if (_isKeyboardVisible) {
      initialSize = (initialSize + 0.1).clamp(0.5, 0.9);
    }

    if (kIsWeb) {
      return CouponDetailsContent(coupon: widget.coupon);
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.3,
        maxChildSize: 0.95,
        snapSizes: [0.3, 0.5, 0.7, 0.9],
        snap: true,
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: AppColors.thirdColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              CouponDetailsContent(
                coupon: widget.coupon,
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ],
          );
        },
      ),
    );
  }

  double _calculateContentHeight(BuildContext context) {
    // Estimate content height based on text length
    final titleHeight = 40.0; // Approximate height for title
    final shortDescHeight = _estimateTextHeight(widget.coupon.shortDescription, 16, context);
    final descHeight = _estimateTextHeight(widget.coupon.description, 16, context);
    final buttonHeight = 80.0; // Button + padding
    final padding = 80.0; // Top and bottom padding
    
    return titleHeight + shortDescHeight + descHeight + buttonHeight + padding;
  }

  double _estimateTextHeight(String text, double fontSize, BuildContext context) {
    if (text.isEmpty) return 0;
    
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(fontSize: fontSize, height: 1.5),
      ),
      maxLines: null,
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout(maxWidth: MediaQuery.of(context).size.width - 64); // Account for padding
    return textPainter.size.height;
  }
}

class CouponDetailsContent extends StatelessWidget {
  final CouponModel coupon;
  final ScrollController? scrollController;
  final bool isKeyboardVisible;

  const CouponDetailsContent({
    required this.coupon,
    this.scrollController,
    this.isKeyboardVisible = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: kIsWeb
                    ? const EdgeInsets.all(24.0)
                    : const EdgeInsets.symmetric(vertical: 24, horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      coupon.name,
                      style: appTextTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    verticalSpaceMedium,
                    Text(
                      coupon.shortDescription,
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    Text(
                      coupon.description,
                      style: appTextTheme.headlineSmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                    
                 ],
                ),
              ),
            ),
          ),
          
          // Got it button
          Padding(
            padding: kIsWeb ? const EdgeInsets.all(24.0) : const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  "Got it!",
                  style: appTextTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: kIsWeb ? 18 : 18.sp,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
