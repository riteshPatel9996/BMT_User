import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/option_selection_tile.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

enum PropertySize {
  oneBhk,
  twoBhk,
  threeBhk,
  fourBhk,
  fiveBhk,

  sqft1200to2000,
  sqft2001to3000,
  sqft3001to4000,
  sqft4001to5000,
  sqft5001to6000,
  sqft6001to7500;

  String get title => switch (this) {
        oneBhk => '1 BHK',
        twoBhk => '2 BHK',
        threeBhk => '3 BHK',
        fourBhk => '4 BHK',
        fiveBhk => '5 BHK',
        sqft1200to2000 => '1200 to 2000 sqft',
        sqft2001to3000 => '2001 to 3000 sqft',
        sqft3001to4000 => '3001 to 4000 sqft',
        sqft4001to5000 => '4001 to 5000 sqft',
        sqft5001to6000 => '5001 to 6000 sqft',
        sqft6001to7500 => '6001 to 7500 sqft',
      };

  static List<PropertySize> get sqftOptions => [
        sqft1200to2000,
        sqft2001to3000,
        sqft3001to4000,
        sqft4001to5000,
        sqft5001to6000,
        sqft6001to7500,
      ];

  static List<PropertySize> get bhkOptions => [
        oneBhk,
        twoBhk,
        threeBhk,
        fourBhk,
        fiveBhk,
      ];
}

class PropertySizeForm extends HookWidget {
  const PropertySizeForm({
    super.key,
    required this.selectedPropertySize,
    required this.onProceed,
    required this.totalSteps,
    required this.currentStep,
    required this.options,
  });

  final ValueNotifier<PropertySize?> selectedPropertySize;
  final List<PropertySize> options;
  final Function() onProceed;
  final int totalSteps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xfff2f2f2).withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Property size',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontSize: kIsWeb ? 22 : 22.sp,
                ),
                maxLines: 5,
              ),
              verticalSpaceSmall,
              ...options.map(
                (e) {
                  final isSelected = selectedPropertySize.value == e;
                  return OptionSelectionTile(
                    title: e.title,
                    isSelected: isSelected,
                    value: e,
                    onTap: () {
                      selectedPropertySize.value = e;
                    },
                  );
                },
              ),
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: selectedPropertySize.value == null
              ? null
              : () {
                  onProceed();
                },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
