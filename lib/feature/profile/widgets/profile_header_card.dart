import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';

class ProfileHeaderCard extends StatelessWidget {
  final String name;
  final String phoneNumber;
  void Function()? onTap;

   ProfileHeaderCard({
    super.key,
    required this.name,
    required this.phoneNumber,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              name,
              style:appTextTheme.titleMedium
            ),
            InkWell(
                onTap: onTap,
                child: SvgPicture.asset(SvgPaths.editIcon,
                  colorFilter: const ColorFilter.mode(AppColors.thirdColor, BlendMode.srcIn),
                  // color: const Color(0xffCACACA
                  ),)
                // const Icon(Icons.mode_edit_outlined,color: Color(0xffCACACA),)
          ],
        ),
        verticalSpaceTiny,
        Text(
          phoneNumber,
          style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A))
        ),
      ],
    );
  }
} 