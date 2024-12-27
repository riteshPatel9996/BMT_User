import 'dart:async';

import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ScrollingServices extends ConsumerWidget {
  const ScrollingServices({super.key, required this.width});
  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final serviceTags = [
      // First line - scrolls right
      [
        {'title': 'Pest Treatment', 'isHighlighted': false},
        {'title': 'Vastu Consultation', 'isHighlighted': false},
        {'title': 'BMT for the Mumbai Police', 'isHighlighted': false},
        {'title': 'Interior Painting', 'isHighlighted': false},
        {'title': 'Chef at home', 'isHighlighted': false},
      ],
      // Second line - scrolls left
      [
        {'title': 'Car Spa', 'isHighlighted': false},
        {'title': 'Home Gardening', 'isHighlighted': false},
        {'title': 'Bike Cleaning', 'isHighlighted': false},
        {'title': 'Express Cleaning at 50% off', 'isHighlighted': true},
        {'title': 'Bed Bugs Treatment', 'isHighlighted': false},
      ],
      // Third line - scrolls right
      [
        {'title': 'Fridge Cleaning', 'isHighlighted': false},
        {'title': 'Termite Treatment', 'isHighlighted': false},
        {'title': 'BMT Club @ ₹29 ONLY', 'isHighlighted': true},
        {'title': 'Deep Cleaning', 'isHighlighted': false},
        {'title': 'Vastu Consultation', 'isHighlighted': false},
      ],
      [
        {'title': 'Fridge Cleaning', 'isHighlighted': false},
        {'title': 'Termite Treatment', 'isHighlighted': false},
        {'title': 'BMT Club @ ₹29 ONLY', 'isHighlighted': true},
        {'title': 'Deep Cleaning', 'isHighlighted': false},
        {'title': 'Vastu Consultation', 'isHighlighted': false},
      ],
    ];

    final horizontalPadding = width * 0.1;
    final List<ScrollController> controllers = List.generate(
      isMobileDevice ? 4 : 3,
      (index) => ScrollController(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (int i = 0; i < controllers.length; i++) {
        _startContinuousScroll(controllers[i], i == 1);
      }
    });
    return Container(
      height: isMobileDevice ? 250 : 230,
      child: Column(
        children: List.generate(isMobileDevice ? 4 : 3, (lineIndex) {
          return Container(
            height: 40,
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              controller: controllers[lineIndex],
              scrollDirection: Axis.horizontal,
              itemCount: serviceTags[lineIndex].length *
                  2, // Double the items for continuous scroll
              itemBuilder: (context, index) {
                final tag = serviceTags[lineIndex]
                    [index % serviceTags[lineIndex].length];
                return Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                    ),
                    decoration: BoxDecoration(
                      color: tag['isHighlighted'] == true &&
                              tag['title'] != "BMT Club @ ₹29 ONLY"
                          ? const Color(0xFFEBEBEB)
                          : null,
                      gradient: tag['title'] == "BMT Club @ ₹29 ONLY"
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF61007D),
                                Color(0xFFB000E3),
                              ],
                            )
                          : null,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.greyColor),
                    ),
                    child: Row(
                      children: [
                        Text(
                          tag['title'] as String,
                          style: appTextTheme.bodyMedium?.copyWith(
                            foreground: tag['title'] != "BMT Club @ ₹29 ONLY"
                                ? null
                                : Paint()
                              ?..shader = const LinearGradient(
                                colors: [
                                  Color(0xFFFFEA75), // #FFEA75
                                  Color(0xFFFEE66C), // #FEE66C
                                  Color(0xFFFDD84E), // #FDD84E
                                  Color(0xFFF8AF3C), // #F8AF3C
                                  Color(0xFFBD7611), // #BD7611
                                ],
                                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                              ).createShader(
                                const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                              ),
                            color: tag['title'] != "BMT Club @ ₹29 ONLY"
                                ? AppColors.greyColor2
                                : tag['isHighlighted'] == true &&
                                        tag['title'] != "BMT Club @ ₹29 ONLY"
                                    ? const Color(0XFF6A6A6A)
                                    : null,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (tag['title'] == "BMT Club @ ₹29 ONLY")
                          ShaderMask(
                            shaderCallback: (Rect bounds) {
                              return const LinearGradient(
                                colors: [
                                  Color(0xFFFFEA75), // #FFEA75
                                  Color(0xFFFEE66C), // #FEE66C
                                  Color(0xFFFDD84E), // #FDD84E
                                  Color(0xFFF8AF3C), // #F8AF3C
                                  Color(0xFFBD7611), // #BD7611
                                ],
                                stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                              ).createShader(bounds);
                            },
                            child: Icon(
                              Icons.arrow_outward,
                              size: 20,
                              color: tag['title'] == "BMT Club @ ₹29 ONLY"
                                  ? Colors.white
                                  : Colors.white,
                            ),
                          ),
                        if (tag['title'] != "BMT Club @ ₹29 ONLY")
                          Icon(
                            Icons.arrow_outward,
                            size: 20,
                            color: AppColors.greyColor2,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }

  void _startContinuousScroll(ScrollController controller, bool isReverse) {
    const duration = Duration(milliseconds: 20);
    const pixelsPerFrame = 1.0;

    Timer.periodic(duration, (timer) {
      if (!controller.hasClients) return;

      final maxScroll = controller.position.maxScrollExtent;
      final currentScroll = controller.offset;

      if (isReverse) {
        // Scroll left
        if (currentScroll <= 0) {
          controller.jumpTo(maxScroll);
        } else {
          controller.jumpTo(currentScroll - pixelsPerFrame);
        }
      } else {
        // Scroll right
        if (currentScroll >= maxScroll) {
          controller.jumpTo(0);
        } else {
          controller.jumpTo(currentScroll + pixelsPerFrame);
        }
      }
    });
  }
}
