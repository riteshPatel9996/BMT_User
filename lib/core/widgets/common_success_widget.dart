import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/core/widgets/loader.dart';
import 'package:flutter/material.dart';
import '../theme/text_theme.dart';
import '../utility/design_utility.dart';

class CommonSuccessWidget extends StatelessWidget {
  CommonSuccessWidget({super.key, required this.successText});
  final String successText;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    return CommonWebModalSheet(
        child: SizedBox(
          width: screenWidth * 0.3,
          height: screenHeight * 0.4,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CommonSuccessTickGifLoader(),
                verticalSpaceMedium,
                Text(
                  successText,
                  style: appTextTheme.titleSmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                verticalSpaceRegular,
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Close',
                    style: appTextTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ));
  }
}
