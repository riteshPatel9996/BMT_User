import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class RatingModalSheet extends StatelessWidget {

  const RatingModalSheet({
    super.key,
  });

  static Future<void> show(BuildContext context,) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (BuildContext context) => const RatingModalSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking #21938',
            style: appTextTheme.titleMedium,),
          verticalSpaceRegular,
          Row(
            children: [
              Text(
                'You rated ',
                style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary),
              ),
              horizontalSpaceSmall,
              Row(
                children: List.generate(
                  5,
                  (index) => const Icon(
                     Icons.star ,
                    size: 24,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Spacer(),
              Text("23 Jun",style: appTextTheme.labelMedium?.copyWith(color: const Color(0xff6A6A6A)),)
            ],
          ),
          verticalSpaceMedium,
          Text(
            'Forem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicit udin lacus, ut interdum tellus elit sed risus. Maecenas eget condimentum velit, sit amet feugiat lectus. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per',
            style: appTextTheme.headlineSmall?.copyWith(
              color: const Color(0xFF6A6A6A),
            ),
          ),
          verticalSpaceMedium,
          Text(
            "Thank you for your sweet words!♥️",
            style: appTextTheme.bodyMedium?.copyWith(
              color: AppColors.primary,
            ),
          ),
          verticalSpaceMedium,
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child:  Text("You're welcome!",style: appTextTheme.bodyMedium,),
            ),
          ),
        ],
      ),
    );
  }
} 