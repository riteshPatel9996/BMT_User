import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gradient_borders/box_borders/gradient_box_border.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utility/design_utility.dart';

class ClubHeader extends StatelessWidget {
  const ClubHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              border: const GradientBoxBorder(
                gradient: LinearGradient(
                    colors: [Color(0XFFFFEA75), Color(0xFFBD7611)]),
              ),
              borderRadius: BorderRadius.circular(12)),
          child: Center(child: SvgPicture.asset(SvgPaths.exclusiveMembership)),
        ),
        verticalSpaceRegular,
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0XFFFFEA75), Color(0xFFBD7611)]),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text('Save more than ₹12000 Annually',
                style: appTextTheme.titleSmall
                    ?.copyWith(color: AppColors.primary)),
          ),
        ),
        verticalSpaceRegular,
        Text('Explore Benefits',
            style: appTextTheme.bodySmall?.copyWith(color: Colors.white)),
        const Icon(
          Icons.keyboard_arrow_down,
          color: Colors.white,
        ),
      ],
    );
  }
}
