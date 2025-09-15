import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/widgets/cart_widget/pledge_to_dignity_modal_sheet.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';

class ServiceAgreementList extends StatelessWidget {
  const ServiceAgreementList({
    this.isDignityPledgeAccepted = false,
    this.onPledgeAccepted,
    super.key
  });

  final bool isDignityPledgeAccepted;
  final VoidCallback? onPledgeAccepted;

  void _showPledgeModal(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    if (kIsWeb && isDesktopView) {
      showDialog(
        context: context,
        builder: (context) => PledgeToDignityModalSheet(
          onPledgeAccepted: onPledgeAccepted,
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => PledgeToDignityModalSheet(
          onPledgeAccepted: onPledgeAccepted,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    return Column(
      children: [
        Row(
          children: [
            isDignityPledgeAccepted
                ? SvgPicture.asset(
                    SvgPaths.checkTaskAlt,
                    height: isMobile ? 24 : 20,
                    width: isMobile ? 24 : 20,
                    color: AppColors.primary,
                  )
                : Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      border: Border.all(width: 2.5, color: AppColors.primary),
                      shape: BoxShape.circle,
                      color: Colors.transparent,
                    ),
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
            isDignityPledgeAccepted
                ? SvgPicture.asset(
                    SvgPaths.checkTaskAlt,
                    height: isMobile ? 24 : 20,
                    width: isMobile ? 24 : 20,
                    color: AppColors.primary,
                  )
                : Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      border: Border.all(width: 2.5, color: AppColors.primary),
                      shape: BoxShape.circle,
                      color: Colors.transparent,
                    ),
                  ),
            horizontalSpaceSmall,
            Text('I solemnly ',
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: AppColors.secondary)),
            GestureDetector(
              onTap: () {
                _showPledgeModal(context);
              },
              child: Text("pledge to uphold dignity.",
                  style: appTextTheme.headlineSmall?.copyWith(
                      color: AppColors.secondary,
                      decoration: TextDecoration.underline)),
            )
          ],
        ),
      ],
    );
  }
}
