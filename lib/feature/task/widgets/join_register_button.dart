import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/gradients.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class JoinRegisterButtons extends StatelessWidget {
  const JoinRegisterButtons({super.key});

  @override
  Widget build(BuildContext context) {
    final isWeb = kIsWeb;

    return Row(mainAxisAlignment: MainAxisAlignment.end, children: [
      Container(
        padding:
            EdgeInsets.symmetric(vertical: 16, horizontal: isWeb ? 58 : 28),
        decoration: BoxDecoration(
          gradient: Gradients.secondaryGradient,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text("Join Now",
            style: appTextTheme.titleSmall?.copyWith(
                fontSize: 14,
                fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
      ),
      isWeb ? horizontalSpaceSmall : horizontalSpaceTiny,
      Container(
        padding:
            EdgeInsets.symmetric(vertical: 16, horizontal: isWeb ? 45 : 15),
        decoration: BoxDecoration(
          color: AppColors.orangeColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text("Register Now",
            style: appTextTheme.titleSmall?.copyWith(
                fontSize: 14,
                color: Colors.white,
                fontWeight: isWeb ? FontWeight.w400 : FontWeight.w500)),
      )
    ]);
  }
}
