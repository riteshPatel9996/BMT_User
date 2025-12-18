import 'dart:async';
import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/home/models/home_data_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/provider/check_device_provider.dart';
import '../../../../core/provider/guest_login_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_theme.dart';
import '../../../../core/utility/design_utility.dart';
import '../../../../core/router/app_router.gr.dart';

class InfoChipsSection extends ConsumerStatefulWidget {
  const InfoChipsSection({super.key, required this.section});
  final HomeSectionModel section;

  @override
  ConsumerState<InfoChipsSection> createState() => _ScrollingServicesState();
}

class _ScrollingServicesState extends ConsumerState<InfoChipsSection> {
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

  void _handleItemTap(String title, int lineIndex, int originalIndex, ActionModel? action, String? styleType) {
    debugPrint('Tapped on: $title (Row: $lineIndex, Item: $originalIndex)');
    
    // Handle club navigation
    if (styleType == 'club') {
      if (AuthGuard.requireAuth(context, ref)) {
        context.router.push(const BmtClubRoute());
      }
      return;
    }
    
    if (action != null) {
      // Handle different action types
      switch (action.type) {
        case 'NAVIGATE_TO_SCREEN':
          // Navigate to specific screen
          debugPrint('Navigate to screen: ${action.value}');
          break;
        case 'VIEW_SERVICE':
          // Navigate to TaskCategoriesPage for service viewing
          debugPrint('View service: ${action.value}');
          _navigateToTaskCategory(title, action);
          return;
        default:
          debugPrint('Unknown action type: ${action.type}');
      }
    }
    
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

  void _navigateToTaskCategory(String title, ActionModel action) {
    // Get the service ID from the action value
    final serviceIdString = action.value;
    if (serviceIdString == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Service ID not available')),
      );
      return;
    }

    final serviceId = int.tryParse(serviceIdString);
    if (serviceId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid Service ID')),
      );
      return;
    }

    // Get the first category ID from the action
    final categoryId = action.categoryIds?.isNotEmpty == true 
        ? action.categoryIds!.first 
        : 1; // Default category ID if none provided
    
    debugPrint('Navigating to TaskCategoriesPage with categoryId: $categoryId, title: $title');
    
    if (kIsWeb) {
      context.router.push(TaskCategoriesWebRoute(
        categoryId: categoryId,
        serviceId: serviceId,
      ));
    } else {
      context.router.push(TaskCategoriesRoute(
        categoryId: categoryId,
        serviceId: serviceId,
      ));
    }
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

    // Get data from API
    final items = widget.section.items ?? [];
    
    // Create 4 rows with the API data repeated
    final List<List<Map<String, dynamic>>> serviceTags = [];
    for (int i = 0; i < 4; i++) {
      final rowData = items.map((item) {
        final data = item.data;
        if (data == null) return null;
        
        return {
          'title': data.text ?? '',
          'styleType': data.styleType ?? 'general',
          'action': data.action,
          'isHighlighted': data.styleType == 'club' || data.styleType == 'enterprise',
        };
      }).where((item) => item != null).cast<Map<String, dynamic>>().toList();
      
      serviceTags.add(rowData);
    }

    return Column(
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
                clipBehavior: Clip.none,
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
                       onTap: () => _handleItemTap(title, lineIndex, originalIndex, tag['action'], tag['styleType']),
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
                             color: _getContainerColor(tag['styleType']),
                             gradient: _getContainerGradient(tag['styleType']),
                             borderRadius: BorderRadius.circular(8),
                             border: _getBorder(tag['styleType'], isThisItemHovered),
                           ),
                          child: Row(
                            children: [
                              Text(
                                title,
                                style: appTextTheme.bodyMedium?.copyWith(
                                  foreground: _getTextForeground(tag['styleType']),
                                  color: _getTextColor(tag['styleType']),
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              if (tag['styleType'] == 'club')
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
                                  child: const Icon(
                                    Icons.arrow_outward,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                )
                              else
                                Icon(
                                  Icons.arrow_outward,
                                  size: 20,
                                  color: _getIconColor(tag['styleType']),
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

  Color? _getContainerColor(String? styleType) {
    switch (styleType) {
      case 'enterprise':
        return const Color(0xffCACACA);
      case 'general':
        return null; // No background color for general
      case 'club':
        return null; // Use gradient instead
      default:
        return null;
    }
  }

  LinearGradient? _getContainerGradient(String? styleType) {
    switch (styleType) {
      case 'club':
        return const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF61007D),
            Color(0xFFB000E3),
          ],
        );
      default:
        return null;
    }
  }

  Paint? _getTextForeground(String? styleType) {
    if (styleType == 'club') {
      return Paint()
        ..shader = const LinearGradient(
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
        );
    }
    return null;
  }

  Color? _getTextColor(String? styleType) {
    switch (styleType) {
      case 'club':
        return null; // Use foreground shader instead
      case 'enterprise':
        return const Color(0XFF6A6A6A);
      case 'general':
        return AppColors.greyColor2;
      default:
        return AppColors.greyColor2;
    }
  }

  Color _getIconColor(String? styleType) {
    switch (styleType) {
      case 'club':
        return Colors.white;
      case 'enterprise':
        return AppColors.greyColor2;
      case 'general':
        return AppColors.greyColor2;
      default:
        return AppColors.greyColor2;
    }
  }

  Border? _getBorder(String? styleType, bool isHovered) {
    switch (styleType) {
      case 'general':
        return Border.all(
          color: isHovered
              ? const Color(0xFF61007D) // Purple color for hovered item
              : const Color(0xff6A6A6A),
        );
      case 'club':
        return null; // No border for club chips
      case 'enterprise':
        return null; // No border for enterprise chips
      default:
        return null; // No border by default
    }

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
