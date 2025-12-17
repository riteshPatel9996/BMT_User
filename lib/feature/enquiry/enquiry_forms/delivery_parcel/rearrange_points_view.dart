import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RearrangePointsView extends HookWidget {
  const RearrangePointsView(
      {super.key,
      required this.addressPoints,
      required this.onProceed,
      required this.totalSteps,
      required this.currentStep});

  final List<AddressPoint> addressPoints;
  final Function(List<AddressPoint>) onProceed;
  final int totalSteps;
  final int currentStep;
  @override
  Widget build(BuildContext context) {
    final points = useState(addressPoints);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rearrange addresses',
          style: appTextTheme.bodyMedium?.copyWith(
            fontSize: kIsWeb ? 24 : 24.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.primary,
          ),
          maxLines: 5,
        ),
        verticalSpaceRegular,
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.3,
          child: ReorderableListView(
            onReorder: (oldIndex, newIndex) {
              if (oldIndex < newIndex) {
                newIndex -= 1;
              }
              final tempList = List<AddressPoint>.from(points.value);
              final item = tempList.removeAt(oldIndex);
              tempList.insert(newIndex, item);
              points.value = tempList;
            },
            children: [
              for (var index = 0; index < points.value.length; index++)
                Padding(
                  key: ValueKey(points.value[index]),
                  padding: const EdgeInsets.only(right: 5, left: 5, bottom: 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              points.value[index].addressName ?? 'Home',
                              style: appTextTheme.bodyMedium?.copyWith(
                                fontSize: kIsWeb ? 16 : 16.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primary,
                              ),
                            ),
                            verticalSpaceSmall,
                            Text(
                              points.value[index].address ?? '',
                              maxLines: 10,
                              style: appTextTheme.bodyMedium?.copyWith(
                                fontSize: kIsWeb ? 14 : 14.sp,
                                fontWeight: FontWeight.w400,
                                color: AppColors.blackColor2,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.drag_handle),
                    ],
                  ),
                ),
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: () {
            onProceed(points.value);
          },
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
