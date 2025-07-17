import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';

class AnimatedTextCarousel extends StatefulWidget {
  final bool isMobileDevice;
  final bool isTablet;

  const AnimatedTextCarousel({
    super.key,
    required this.isMobileDevice,
    this.isTablet = false,
  });

  @override
  State<AnimatedTextCarousel> createState() => _AnimatedTextCarouselState();
}

class _AnimatedTextCarouselState extends State<AnimatedTextCarousel>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  int _subtitleCharIndex = 0;
  late AnimationController _subtitleController;
  late Animation<double> _subtitleAnimation;

  final List<Map<String, String>> _texts = [
    {
      'title': 'Experience the change with our',
      'subtitle': '12+ expert services',
    },
    {
      'title': 'Experience the change with our',
      'subtitle': 'trained professionals verified by securitas',
    },
    {
      'title': 'Experience the change with our',
      'subtitle': 'customizable high-definition deep cleaning Solutions',
    },
    {
      'title': 'Experience the change with our',
      'subtitle': 'social initiatives smart steps for a better life',
    },
    {
      'title': 'Experience the change with our',
      'subtitle': 'one stop solution for custom professional services',
    },
  ];

  @override
  void initState() {
    super.initState();
    _subtitleController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
    );
    _subtitleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _subtitleController,
      curve: Curves.easeInOut,
    ));
    _startAnimation();
  }

  void _startAnimation() {
    _subtitleCharIndex = 0;
    _animateSubtitle();
  }

  void _animateSubtitle() {
    if (_subtitleCharIndex < _texts[_currentIndex]['subtitle']!.length) {
      _subtitleController.reset();
      _subtitleController.forward();

      Future.delayed(const Duration(milliseconds: 120), () {
        if (mounted) {
          setState(() {
            _subtitleCharIndex++;
          });
          _animateSubtitle();
        }
      });
    } else {
      // All characters animated, wait and move to next
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _currentIndex = (_currentIndex + 1) % _texts.length;
          });
          _startAnimation();
        }
      });
    }
  }

  @override
  void dispose() {
    _subtitleController.dispose();
    super.dispose();
  }

  String _getSubtitleText() {
    return _texts[_currentIndex]['subtitle']!.substring(0, _subtitleCharIndex);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Animated title with typewriter effect
        AnimatedTextKit(
          key: ValueKey(_currentIndex),
          animatedTexts: [
            TypewriterAnimatedText(
              _texts[_currentIndex]['title']!,
              textStyle: appTextTheme.titleLarge?.copyWith(
                foreground: Paint()
                  ..shader = widget.isTablet
                      ? linearGradientTextColor
                      : linearGradientTextColorWeb,
                fontSize: widget.isMobileDevice
                    ? 24
                    : widget.isTablet
                    ? 35
                    : 48,
                fontWeight: FontWeight.w700,
              ),
              speed: const Duration(milliseconds: 80),
              cursor: '',
            ),
          ],
          totalRepeatCount: 1,
          displayFullTextOnTap: false,
        ),
        const SizedBox(height: 8),
        // Custom character-by-character fade animation for subtitle
        AnimatedBuilder(
          animation: _subtitleAnimation,
          builder: (context, child) {
            return Text(
              _getSubtitleText(),
              textAlign: TextAlign.center,
              style: appTextTheme.titleLarge?.copyWith(
                fontSize: widget.isMobileDevice
                    ? 24
                    : widget.isTablet
                    ? 35
                    : 48,
                color: AppColors.orangeColor,
                fontWeight: FontWeight.w600,
              ),
            );
          },
        ),
      ],
    );
  }
}

// Column _buildMiddleText(bool isMobileDevice, {bool isTablet = false}) {
//     return Column(
//       mainAxisAlignment: MainAxisAlignment.center,
//       crossAxisAlignment: CrossAxisAlignment.center,
//       children: [
//         Text(
//           "Experience the change with our ",
//           textAlign: TextAlign.center,
//           style: appTextTheme.titleLarge?.copyWith(
//               foreground: Paint()
//                 ..shader = isTablet
//                     ? linearGradientTextColor
//                     : linearGradientTextColorWeb,
//               fontSize: isMobileDevice
//                   ? 24
//                   : isTablet
//                       ? 35
//                       : 48),
//         ),
//         Text(
//           "trained professionals verified by securitas",
//           textAlign: TextAlign.center,
//           style: appTextTheme.titleLarge?.copyWith(
//               fontSize: isMobileDevice
//                   ? 24
//                   : isTablet
//                       ? 35
//                       : 48,
//               color: AppColors.orangeColor),
//         ),
//       ],
//     );
//   }