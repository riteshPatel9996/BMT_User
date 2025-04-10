import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../core/utility/design_utility.dart';

class ProcedureTimelineStepsWidget extends StatelessWidget {
  final Widget icon;
  final String title;
  final String description;
  final bool isFirst;
  final bool isLast;

  const ProcedureTimelineStepsWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Color(0xffD9D9D9),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(child: icon),
                    ),
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: AppColors.primary,
                    ),
                  ),
              ],
            ),
          ),
          horizontalSpaceRegular,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: appTextTheme.bodyMedium?.copyWith(
                    color:kIsWeb?const Color(0xff222222) : AppColors.secondary,

                  ),
                ),
                verticalSpaceSmall,
                Text(
                  description,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.secondary,
                    fontSize: kIsWeb? 14:12
                  ),
                ),
                SizedBox(height: isLast ? 0 : 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
