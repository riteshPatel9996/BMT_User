import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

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
                child: const Icon(Icons.mode_edit_outlined,color: Color(0xffCACACA),))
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