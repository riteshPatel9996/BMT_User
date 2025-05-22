import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/symmetric_padding.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class FeaturedTaskCard extends ConsumerWidget {
  const FeaturedTaskCard({
    super.key,
    required this.isMobile,
    required this.screenWidth,
  });

  final bool isMobile;
  final double screenWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    return isMobileDevice
        ? SymmetricPadding.horizontal(
            child: Container(
              clipBehavior: Clip.antiAlias,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xff61007D), Color(0xffB000E3)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 1.0],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: IntrinsicHeight(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                        flex: 3,
                        child: Container(
                          decoration: const BoxDecoration(
                              image: DecorationImage(
                                  image: AssetImage(AppPaths.carPersonIcon),
                                  fit: BoxFit.cover)),
                        )),
                    Flexible(
                      flex: 2,
                      child: Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0XFFB000E3),
                              Color(0XFF61007D),
                            ],
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 10 : 24,
                                vertical: isMobile ? 8 : 12,
                              ),
                              color: AppColors.orangeColor,
                              child: Text('Featured Task',
                                  style: appTextTheme.bodyMedium
                                      ?.copyWith(fontSize: 15)),
                            ),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 10 : 24,
                                vertical: isMobile ? 8 : 12,
                              ),
                              color: const Color(0XFF61007D),
                              child: Text('Flat 50% off',
                                  style: appTextTheme.bodyMedium
                                      ?.copyWith(fontSize: 15)),
                            ),
                            verticalSpaceSemiLarge,
                            Container(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Color(0xffB000E3),
                                    Color(0xff61007D),
                                  ],
                                ),
                              ),
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Car cleaning',
                                        style: appTextTheme.bodyMedium
                                            ?.copyWith(fontSize: 19)),
                                    verticalSpaceSmall,
                                    RichText(
                                      text: TextSpan(
                                        children: [
                                          TextSpan(
                                              text: 'Starting at ',
                                              style: appTextTheme.headlineSmall
                                                  ?.copyWith(
                                                      fontSize: 15,
                                                      color:
                                                          AppColors.orangeColor)),
                                          TextSpan(
                                            text: '₹64 ',
                                            style: appTextTheme.headlineSmall
                                                ?.copyWith(
                                                    color: AppColors.orangeColor,
                                                    fontSize: 15,
                                                    decoration: TextDecoration
                                                        .lineThrough),
                                          ),
                                        ],
                                      ),
                                    ),
                                    verticalSpaceSuperTiny,
                                    Text('₹32 an hour',
                                        style: appTextTheme.headlineSmall
                                            ?.copyWith(
                                                fontSize: 15,
                                                color: Colors.white)),
                                    verticalSpaceRegular
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        : SizedBox(
            width: screenWidth * 0.25,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Featured Task and Flat 50% off header
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 24,
                            vertical: isMobile ? 8 : 12,
                          ),
                          color: AppColors.orangeColor,
                          child: Text('Featured Task',
                              style: appTextTheme.bodyMedium),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: isMobile ? 16 : 24,
                            vertical: isMobile ? 8 : 12,
                          ),
                          color: AppColors.primary,
                          child: Text('Flat 50% off',
                              style: appTextTheme.bodyMedium),
                        ),
                      ),
                    ],
                  ),
                  // Car cleaning content
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xffB000E3),
                            Color(0xff61007D),
                          ],
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(isMobile ? 16 : 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Car cleaning',
                            style: appTextTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                    text: 'Starting at ',
                                    style: appTextTheme.labelMedium),
                                TextSpan(
                                  text: '₹64 ',
                                  style: appTextTheme.labelMedium?.copyWith(
                                    color: AppColors.orangeColor,
                                    decoration: TextDecoration.lineThrough,
                                  ),
                                ),
                                TextSpan(
                                  text: '₹32 an hour',
                                  style: appTextTheme.bodyMedium
                                      ?.copyWith(fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Image section
                  Expanded(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        ClipRRect(
                           borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            AppPaths.carPersonIcon,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: isMobile ? 40 : 80,
                          child: SvgPicture.asset(
                            SvgPaths.bookMyTaskClub,
                            width: isMobile ? 60 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
