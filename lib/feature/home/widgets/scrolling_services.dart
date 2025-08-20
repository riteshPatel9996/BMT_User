import 'dart:async';

import 'package:bookmytask/core/provider/check_device_provider.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/common_model_sheet.dart';

class ScrollingServices extends ConsumerStatefulWidget {
  const ScrollingServices({super.key, required this.width});
  final double width;

  @override
  ConsumerState<ScrollingServices> createState() => _ScrollingServicesState();
}

class _ScrollingServicesState extends ConsumerState<ScrollingServices> {
  final List<Timer> _scrollTimers = [];
  final List<bool> _isRowHovered = [false, false, false, false];
  int? _hoveredRowIndex;
  int? _hoveredItemIndex;
  List<ScrollController>? _controllers;
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    
    // Cancel all timers
    for (var timer in _scrollTimers) {
      timer.cancel();
    }
    _scrollTimers.clear();
    
    // Dispose all scroll controllers
    if (_controllers != null) {
      for (var controller in _controllers!) {
        controller.dispose();
      }
    }
    
    super.dispose();
  }

  @override
  void deactivate() {
    // Cancel timers when widget is deactivated (e.g., during navigation)
    for (var timer in _scrollTimers) {
      timer.cancel();
    }
    _scrollTimers.clear();
    super.deactivate();
  }

  @override
  void didUpdateWidget(ScrollingServices oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Handle any widget updates if needed
  }

  void _updateControllersForDevice(bool isMobileDevice) {
    final expectedControllerCount = isMobileDevice ? 4 : 3;
    
    // Only recreate controllers if the count actually changed
    if (_controllers == null || _controllers!.length != expectedControllerCount) {
      // Cancel existing timers
      for (var timer in _scrollTimers) {
        timer.cancel();
      }
      _scrollTimers.clear();
      
      // Dispose old controllers
      if (_controllers != null) {
        for (var controller in _controllers!) {
          controller.dispose();
        }
      }
      
      // Create new controllers
      _controllers = List.generate(
        expectedControllerCount,
        (index) => ScrollController(),
      );
      
      // Restart scrolling with new controllers
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_isDisposed && mounted) {
          _startAllScrolling();
        }
      });
    }
  }

  void _handleItemTap(String title, int lineIndex, int originalIndex) {
    debugPrint('Tapped on: $title (Row: $lineIndex, Item: $originalIndex)');
    showDialog(
        context: context,
        builder: (context) {
          return CommonWebModalSheet(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text( 'Selected service:',
                  style: appTextTheme.displaySmall
                      ?.copyWith(color: AppColors.secondary),
                ),

                verticalSpaceRegular,
                Text(' $title',
                  style: appTextTheme.displayMedium
                      ?.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          );
        });

  }

  @override
  Widget build(BuildContext context) {
    final isMobileDevice = ref.watch(checkDeviceProvider);
    final expectedControllerCount = isMobileDevice ? 4 : 3;
    
    // Update controllers if device type changed
    _updateControllersForDevice(isMobileDevice);
    
    // Ensure _isRowHovered list has the right length
    if (_isRowHovered.length != expectedControllerCount) {
      _isRowHovered.clear();
      _isRowHovered.addAll(List.generate(expectedControllerCount, (index) => false));
    }
    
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

    return SizedBox(
      height: isMobileDevice ? 250 : 230,
      child: Column(
        children: List.generate(expectedControllerCount, (lineIndex) {
          // Safety check for serviceTags array
          if (lineIndex >= serviceTags.length) {
            return const SizedBox.shrink();
          }
          
          return MouseRegion(
            onEnter: (_) {
              setState(() {
                _isRowHovered[lineIndex] = true;
              });
            },
            onExit: (_) {
              setState(() {
                _isRowHovered[lineIndex] = false;
              });
            },
            child: Container(
              height: 40,
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListView.builder(
                controller: lineIndex < _controllers!.length ? _controllers![lineIndex] : null,
                scrollDirection: Axis.horizontal,
                itemCount: serviceTags[lineIndex].length * 2,
                itemBuilder: (context, index) {
                  final originalIndex = index % serviceTags[lineIndex].length;
                  final tag = serviceTags[lineIndex][originalIndex];
                  final title = tag['title'] as String;
                  
                  final isThisItemHovered = _hoveredRowIndex == lineIndex && 
                      _hoveredItemIndex == index;
                  
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: GestureDetector(
                      onTap: () => _handleItemTap(title, lineIndex, originalIndex),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        onEnter: (_) {
                          setState(() {
                            _isRowHovered[lineIndex] = true;
                            _hoveredRowIndex = lineIndex;
                            _hoveredItemIndex = index;
                          });
                        },
                        onExit: (_) {
                          setState(() {
                            _isRowHovered[lineIndex] = false;
                            if (_hoveredRowIndex == lineIndex && _hoveredItemIndex == index) {
                              _hoveredRowIndex = null;
                              _hoveredItemIndex = null;
                            }
                          });
                        },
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
                            border: Border.all(
                              color: isThisItemHovered
                                  ? const Color(0xFF61007D) // Purple color for hovered item only
                                  : AppColors.thirdColor,
                            ),
                          ),
                          child: Row(
                            children: [
                              Text(
                                title,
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
                                const Icon(
                                  Icons.arrow_outward,
                                  size: 20,
                                  color: AppColors.greyColor2,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        }),
      ),
    );
  }

  void _startContinuousScroll(ScrollController controller, bool isReverse, int rowIndex) {
    const duration = Duration(milliseconds: 20);
    const pixelsPerFrame = 1.0;

    final timer = Timer.periodic(duration, (timer) {
      // Check if widget is still mounted and not disposed
      if (_isDisposed || !mounted) {
        timer.cancel();
        return;
      }
      
      // Check if controller is still valid and has clients
      if (!controller.hasClients || !controller.positions.isNotEmpty) {
        return;
      }
      
      if (_isRowHovered[rowIndex]) return;

      try {
        final maxScroll = controller.position.maxScrollExtent;
        final currentScroll = controller.offset;

        if (isReverse) {
          if (currentScroll <= 0) {
            controller.jumpTo(maxScroll);
          } else {
            controller.jumpTo(currentScroll - pixelsPerFrame);
          }
        } else {
          if (currentScroll >= maxScroll) {
            controller.jumpTo(0);
          } else {
            controller.jumpTo(currentScroll + pixelsPerFrame);
          }
        }
      } catch (e) {
        // If there's an error, cancel the timer to prevent further errors
        timer.cancel();
        debugPrint('Scroll error: $e');
      }
    });
    
    _scrollTimers.add(timer);
  }

  void _startAllScrolling() {
    if (_isDisposed || !mounted || _controllers == null) return;
    
    // Clear existing timers first
    for (var timer in _scrollTimers) {
      timer.cancel();
    }
    _scrollTimers.clear();
    
    for (int i = 0; i < _controllers!.length; i++) {
      _startContinuousScroll(_controllers![i], i == 1, i);
    }
  }
}
