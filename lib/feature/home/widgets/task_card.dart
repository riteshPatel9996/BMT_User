import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:flutter/material.dart';
//
// class TaskCard extends StatelessWidget {
//   const TaskCard({
//     super.key,
//     required this.isDiscounted,
//   });
//   final bool isDiscounted;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey.shade100,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Discount badge
//           Stack(
//             children: [
//               Container(
//                 width: double.infinity,
//                 color: Colors.grey.shade200,
//                 child: Image.asset(AppPaths.carPersonIcon),
//               ),
//               if (isDiscounted)
//                 Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 10,
//                     vertical: 7,
//                   ),
//                   decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                         colors: [
//                           Color(0xFF61007D),
//                           Color(0xFFB000E3),
//                         ],
//                       ),
//                       color: AppColors.primary,
//                       borderRadius: BorderRadius.circular(8)),
//                   child: Text(
//                     'Flat 30% off',
//                     style: appTextTheme.bodySmall?.copyWith(
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           // Task image placeholder
//           Padding(
//             padding: const EdgeInsets.all(12),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'IKEA Assembly',
//                   style: appTextTheme.bodyMedium?.copyWith(
//                     color: AppColors.primary,
//                     fontWeight: FontWeight.w400,
//                   ),
//                 ),
//                 verticalSpaceTiny,
//                 Text(
//                   'Starting at ₹32 an hour',
//                   style: appTextTheme.titleSmall
//                       ?.copyWith(color: AppColors.greyColor2),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class TaskCard extends StatelessWidget {
  final bool isDiscounted;
  final double width;
  final Color color;

  const TaskCard({
    super.key,
    required this.isDiscounted,
    this.color = const Color(0xffF2F2F2),
    this.width = 226,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Make column fit content
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.all(
                  Radius.circular(8),
                ),
                child: Container(
                  height: 159,
                  // height: width * 0.75, // Reduced height proportion to match design
                  width: double.infinity,
                  color: Colors.grey.shade200,
                  child: Image.asset(
                    AppPaths.carPersonIcon,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (isDiscounted)
                Positioned(
                  top: 0,
                  left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF61007D),
                          Color(0xFFB000E3),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child:  Text(
                      'Flat 30% off',
                      style: appTextTheme.titleSmall?.copyWith(color: Colors.white)
                    ),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                 Text(
                  'IKEA Assembly',
                  style: appTextTheme.labelMedium?.copyWith(color: AppColors.primary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Starting at ₹32 an hour',
                  style: appTextTheme.titleSmall?.copyWith(color: const Color(0xff6A6A6A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
