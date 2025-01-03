import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class ProfileMenuItem extends StatelessWidget {
  final String  icon;
  final String title;
  final VoidCallback onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
              height: 35,
              width: 35,
              decoration: BoxDecoration(
                  color: const Color(0xfff2f2f2),
                  borderRadius: BorderRadius.circular(50)),
              child: Center(child: SvgPicture.asset(icon, width: 20,height: 20,))),
          horizontalSpaceSmall,
          Text(title,style: appTextTheme.bodySmall?.copyWith(color: const Color(0xff6A6A6A)),),
        ],
      ),
    );
  }
}
