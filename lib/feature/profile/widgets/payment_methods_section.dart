import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import 'payment_method_item.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaymentMethodsSection extends StatelessWidget {
  const PaymentMethodsSection(
      {super.key, required this.title, required this.widget});
  final String title;
  final Widget widget;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: appTextTheme.labelMedium?.copyWith(
              fontSize: kIsWeb ? 18 : 18.sp,
              color: const Color(0xff6A6A6A)),
        ),
        verticalSpaceRegular,
        Container(
            decoration: BoxDecoration(
                color: const Color(0xfff2f2f2),
                borderRadius: BorderRadius.circular(5)),
            child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color:  Colors.white.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: widget)),
      ],
    );
  }
}
