import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';

class AnimatedTextCarousel extends StatelessWidget {
  final bool isMobileDevice;
  final bool isTablet;

  const AnimatedTextCarousel({
    super.key,
    required this.isMobileDevice,
    this.isTablet = false,
  });

  @override
  Widget build(BuildContext context) {
    const title = 'Experience the change with our';
    
    final subtitles = [
      '12+ expert services',
      'trained professionals verified by securitas',
      'customizable high-definition deep cleaning Solutions',
      'social initiatives smart steps for a better life',
      'one stop solution for custom professional services',
    ];

    final fontSize = isMobileDevice
        ? 24.0
        : isTablet
            ? 35.0
            : 48.0;

    final lineHeight = fontSize * 1.2 ;
    final fixedHeight =isMobileDevice  || isTablet ? lineHeight * 3 :lineHeight *1 ;

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Static title
        Text(
          title,
          textAlign: TextAlign.center,
          style: appTextTheme.titleLarge?.copyWith(
            foreground: Paint()
              ..shader = isTablet
                  ? linearGradientTextColor
                  : linearGradientTextColorWeb,
            fontSize: fontSize,
          ),
        ),
        SizedBox(
          height: fixedHeight,
          child: Center(
            child: DefaultTextStyle(
              style: appTextTheme.titleLarge?.copyWith(
                fontSize: fontSize,
                color: AppColors.orangeColor,
              ) ?? TextStyle(
                fontSize: fontSize,
                color: AppColors.orangeColor,
              ),
              textAlign: TextAlign.center,
              child: AnimatedTextKit(
                animatedTexts: subtitles
                    .map((subtitle) => RotateAnimatedText(
                          subtitle,
                          textAlign: TextAlign.center,
                        ))
                    .toList(),
                repeatForever: true,
                pause: const Duration(milliseconds: 1000),
                displayFullTextOnTap: true,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

