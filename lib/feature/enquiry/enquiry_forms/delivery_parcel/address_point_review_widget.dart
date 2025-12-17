import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/enquiry/enquiry_forms/widgets/enquiry_form_footer.dart';
import 'package:bookmytask/feature/enquiry/service_enquiry_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddressPointReviewWidget extends StatelessWidget {
  const AddressPointReviewWidget({
    super.key,
    required this.addressPoints,
    required this.onProceed,
    required this.onAddAdditionalPoint,
    required this.onRearrangePoints,
    required this.totalSteps,
    required this.currentStep,
  });

  final List<AddressPoint> addressPoints;
  final Function() onProceed;
  final Function() onAddAdditionalPoint;
  final Function() onRearrangePoints;
  final int totalSteps;
  final int currentStep;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          child: Column(
            children: [
              for (var i = 0; i < addressPoints.length; i++)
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
                        i == 0
                            ? 'Pick-up point'
                            : i == 1
                                ? 'Delivery point'
                                : 'Additional Delivery point',
                        style: TextStyle(
                          fontSize: kIsWeb ? 24 : 24.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.primary,
                        ),
                        maxLines: 5,
                      ),
                      verticalSpaceLessThanRegular,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.person,
                            color: AppColors.thirdColor,
                          ),
                          horizontalSpaceSmall,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                               Text(
                                'Contact details',
                                style: TextStyle(
                                  fontSize: kIsWeb ? 12 : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.blackColor,
                                ),
                              ),
                              verticalSpaceTiny,
                              Text(
                                '${addressPoints[i].contactName}|${addressPoints[i].contactNumber}',
                                style: TextStyle(
                                  fontSize: kIsWeb ? 12 : 12.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.greyColor2,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                      const Divider(
                        color: AppColors.thirdColor,
                        thickness: 1,
                        height: 10,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_pin,
                            color: AppColors.thirdColor,
                          ),
                          horizontalSpaceSmall,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                 Text(
                                  'Address',
                                  style: TextStyle(
                                    fontSize: kIsWeb ? 12 : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.blackColor,
                                  ),
                                ),
                                verticalSpaceTiny,
                                Text(
                                  addressPoints[i].address ?? '',
                                  maxLines: 5,
                                  style: TextStyle(
                                    fontSize: kIsWeb ? 12 : 12.sp,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.greyColor2,
                                  ),
                                ),
                              ],
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              if (addressPoints.length < 3) ...[
                verticalSpaceLessThanRegular,
                GestureDetector(
                  onTap: onAddAdditionalPoint,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xfff2f2f2).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.add,
                          color: AppColors.blackColor2,
                        ),
                        horizontalSpaceSmall,
                         Text(
                          'Add additional point',
                          style: TextStyle(
                            fontSize: kIsWeb ? 16 : 16.sp,
                            fontWeight: FontWeight.w500,
                            color: AppColors.blackColor2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              verticalSpaceLessThanRegular,
              GestureDetector(
                onTap: onRearrangePoints,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xfff2f2f2).withOpacity(0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.drag_handle,
                        color: AppColors.blackColor2,
                      ),
                      horizontalSpaceSmall,
                       Text(
                        'Rearrange points',
                        style: TextStyle(
                          fontSize: kIsWeb ? 16 : 16.sp,
                          fontWeight: FontWeight.w500,
                          color: AppColors.blackColor2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpaceLessThanRegular,
            ],
          ),
        ),
        verticalSpaceRegular,
        EnquiryFormFooter(
          totalSteps: totalSteps,
          currentStep: currentStep,
          onProceed: onProceed,
        ),
        verticalSpaceRegular,
      ],
    );
  }
}
