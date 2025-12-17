import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AddressCard extends StatelessWidget {
  final String initial;
  final String title;
  final String address;

  const AddressCard({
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
        child:Column(
          children: [
            IntrinsicHeight(
              child: Row(
                children: [
                  Container(
                    decoration: const BoxDecoration(
                        color: Color(0XFFf2f2f2),
                        shape: BoxShape.circle
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                          initial,
                          style: appTextTheme.titleLarge?.copyWith(color: const Color(0xffCACACA))
                      ),
                    ),
                  ),
                  const SizedBox(width: 8,),
                  const VerticalDivider(
                    color: Color(0xff6A6A6A),
                  ),
                  const SizedBox(width: 8,),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            title,
                            style: appTextTheme.bodyMedium?.copyWith(color: AppColors.primary)
                        ),
                        verticalSpaceRegular,
                        Text(
                            address,
                            style: appTextTheme.bodySmall?.copyWith(
                                fontSize: kIsWeb ? 16 : 16.sp,
                                color: const Color(0xff6A6A6A))
                        ),
                      ],
                    ),
                  ),
                  horizontalSpaceRegular,
                  const Icon(Icons.chevron_right,color: Color(0xff6A6A6A),),
                ],
              ),
            ),

          ],
        )
    );
  }
}