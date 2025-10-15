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
  bool _isExiting = false;
  late AnimationController _enterController;
  late AnimationController _exitController;
  late Animation<Offset> _enterAnimation;
  late Animation<Offset> _exitAnimation;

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
    _enterController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _exitController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _enterAnimation = Tween<Offset>(
      begin: const Offset(0, 1), // Start from bottom
      end: Offset.zero, // End at normal position
    ).animate(CurvedAnimation(
      parent: _enterController,
      curve: Curves.easeOutQuart,
    ));
    
    _exitAnimation = Tween<Offset>(
      begin: Offset.zero, // Start at normal position
      end: const Offset(0, -1), // Exit to top
    ).animate(CurvedAnimation(
      parent: _exitController,
      curve: Curves.easeInQuart,
    ));
    
    _startAnimation();
  }

  void _startAnimation() {
    _enterController.forward();
    
    // Wait for 5 seconds before moving to next text
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        // First, make current text exit upward
        setState(() {
          _isExiting = true;
        });
        
        _exitController.forward().then((_) {
          if (mounted) {
            // After exit animation completes, change the text
            setState(() {
              _currentIndex = (_currentIndex + 1) % _texts.length;
              _isExiting = false;
            });
            _exitController.reset();
            _enterController.reset();
            // Start the new text animation
            _startAnimation();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _enterController.dispose();
    _exitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isExiting
        ? SlideTransition(
            position: _exitAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  _texts[_currentIndex]['title']!,
                  textAlign: TextAlign.center,
                  style: appTextTheme.titleLarge?.copyWith(
                    foreground: Paint()
                      ..shader = widget.isTablet
                          ? linearGradientTextColor
                          : linearGradientTextColorWeb,
                    fontSize: widget.isMobileDevice
                        ? 24
                        : widget.isTablet
                        ? 35
                        : 48,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _texts[_currentIndex]['subtitle']!,
                  textAlign: TextAlign.center,
                  style: appTextTheme.titleLarge?.copyWith(
                    fontSize: widget.isMobileDevice
                        ? 24
                        : widget.isTablet
                        ? 35
                        : 48,
                    color: AppColors.orangeColor,
                  ),
                ),
              ],
            ),
          )
        : SlideTransition(
            position: _enterAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  _texts[_currentIndex]['title']!,
                  textAlign: TextAlign.center,
                  style: appTextTheme.titleLarge?.copyWith(
                    foreground: Paint()
                      ..shader = widget.isTablet
                          ? linearGradientTextColor
                          : linearGradientTextColorWeb,
                    fontSize: widget.isMobileDevice
                        ? 24
                        : widget.isTablet
                        ? 35
                        : 48,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _texts[_currentIndex]['subtitle']!,
                  textAlign: TextAlign.center,
                  style: appTextTheme.titleLarge?.copyWith(
                    fontSize: widget.isMobileDevice
                        ? 24
                        : widget.isTablet
                        ? 35
                        : 48,
                    color: AppColors.orangeColor,
                  ),
                ),
              ],
            ),
          );
  }
}

