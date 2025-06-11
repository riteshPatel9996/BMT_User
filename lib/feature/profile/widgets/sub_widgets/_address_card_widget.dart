import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';

class AddressCardWidget extends StatelessWidget {
  final String initial;
  final String title;
  final String address;

  const AddressCardWidget({
    super.key,
    required this.initial,
    required this.title,
    required this.address,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xffCACACA)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0XFFf2f2f2),
                  child: Text(initial,
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: const Color(0xffCACACA))),
                ),
                horizontalSpaceSmall,
                Text(title,
                    style: appTextTheme.bodyMedium
                        ?.copyWith(color: AppColors.primary)),
                const Spacer(),
                const Icon(Icons.chevron_right),
              ],
            ),
            verticalSpaceRegular,
            Text(address,
                style: appTextTheme.headlineSmall
                    ?.copyWith(color: const Color(0xff6A6A6A))),
          ],
        ));
  }
}
