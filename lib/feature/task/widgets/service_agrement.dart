import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ServiceAgreementList extends StatelessWidget {
  const ServiceAgreementList({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      children: [
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.checkTaskAlt,
              height: isMobile ? 24 : 20,
              width: isMobile ? 24 : 20,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Expanded(
                child: Text(
                    'I agree to provide a ladder and treat the service professional with respect.',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.secondary))),
          ],
        ),
        verticalSpaceSmall,
        Row(
          children: [
            SvgPicture.asset(
              SvgPaths.checkTaskAlt,
              height: isMobile ? 24 : 20,
              width: isMobile ? 24 : 20,
              color: AppColors.primary,
            ),
            horizontalSpaceSmall,
            Text('I solemnly ',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary)),
            Text("pledge to uphold dignity.",
                style: appTextTheme.headlineSmall?.copyWith(
                    color: AppColors.secondary,
                    decoration: TextDecoration.underline))
          ],
        ),
      ],
    );
  }
}
