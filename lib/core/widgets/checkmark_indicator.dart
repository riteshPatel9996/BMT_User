import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:bookmytask/core/utility/design_utility.dart';

class CheckmarkIndicator extends StatelessWidget {
  const CheckmarkIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        horizontalSpaceRegular,
        serviceProvidedIcon(),
        inBtwner(),
        serviceNotProvidedIcon(),
        inBtwner(),
        serviceNotProvidedIcon(),
        horizontalSpaceRegular,
      ],
    );
  }

  Container inBtwner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      width: 2,
      height: 12,
      color: Colors.grey[300],
    );
  }

  Widget serviceNotProvidedIcon() {
    return const Column(
      children: [
        Icon(Icons.close, color: AppColors.blackColor2, size: 20),
      ],
    );
  }

  Widget serviceProvidedIcon() {
    return Column(
      children: [
        Icon(Icons.check, color: AppColors.primary, size: 20),
      ],
    );
  }
}
