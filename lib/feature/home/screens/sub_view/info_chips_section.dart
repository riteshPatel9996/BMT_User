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
  int? _hoveredRowIndex;
  int? _hoveredItemIndex;
  final List<ScrollController> _controllers = [];
  final List<Timer> _scrollTimers = [];
  final List<bool> _isRowHovered = [];
  bool _isDisposed = false;

  @override
  void dispose() {
    _isDisposed = true;
    for (var timer in _scrollTimers) {
      timer.cancel();
    }
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _startContinuousScroll(ScrollController controller, bool isReverse, int rowIndex) {
    const speed = 0.5;
    
    final timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
      if (_isDisposed || !mounted) {
        timer.cancel();
        return;
      }
      if (!controller.hasClients) return;
      if (_isRowHovered[rowIndex]) return;

      final maxScroll = controller.position.maxScrollExtent;
      final halfMax = maxScroll / 2;
      final current = controller.offset;

      double newOffset;
      if (isReverse) {
        newOffset = current - speed;
        if (newOffset <= 0) {
          newOffset = halfMax;
        }
      } else {
        newOffset = current + speed;
        if (newOffset >= halfMax) {
          newOffset = 0;
        }
      }

      controller.jumpTo(newOffset);
    });

    _scrollTimers.add(timer);

    if (isReverse) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (controller.hasClients && !_isDisposed) {
          controller.jumpTo(controller.position.maxScrollExtent / 2);
        }
      });
    }
  }

  Widget _buildChipItem(Map<String, dynamic> tag, int lineIndex, int index) {
    final title = tag['title'] as String;
    final isThisItemHovered = _hoveredRowIndex == lineIndex && _hoveredItemIndex == index;

    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: GestureDetector(
        onTap: () => _handleItemTap(title, lineIndex, index, tag['action'], tag['styleType']),
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) {
            setState(() {
              _hoveredRowIndex = lineIndex;
              _hoveredItemIndex = index;
            });
          },
          onExit: (_) {
            setState(() {
              if (_hoveredRowIndex == lineIndex && _hoveredItemIndex == index) {
                _hoveredRowIndex = null;
                _hoveredItemIndex = null;
              }
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: _getContainerColor(tag['styleType']),
              gradient: _getContainerGradient(tag['styleType']),
              borderRadius: BorderRadius.circular(8),
              border: _getBorder(tag['styleType'], isThisItemHovered),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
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
                          Color(0xFFFFEA75),
                          Color(0xFFFEE66C),
                          Color(0xFFFDD84E),
                          Color(0xFFF8AF3C),
                          Color(0xFFBD7611),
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
    final rowCount = isMobileDevice ? 4 : 3;

    // Get data from API
    final items = widget.section.items ?? [];
    
    // Create rows with the API data
    final List<List<Map<String, dynamic>>> serviceTags = [];
    for (int i = 0; i < rowCount; i++) {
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

    // Initialize controllers if needed
    while (_controllers.length < rowCount) {
      _controllers.add(ScrollController());
      _isRowHovered.add(false);
    }

    // Start scrolling after build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollTimers.isEmpty && !_isDisposed && mounted) {
        for (int i = 0; i < rowCount; i++) {
          _startContinuousScroll(_controllers[i], i == 1, i);
        }
      }
    });

    return Column(
      children: List.generate(rowCount, (lineIndex) {
        if (lineIndex >= serviceTags.length || serviceTags[lineIndex].isEmpty) {
          return const SizedBox.shrink();
        }

        final chips = serviceTags[lineIndex];

        return MouseRegion(
          onEnter: (_) => setState(() => _isRowHovered[lineIndex] = true),
          onExit: (_) => setState(() => _isRowHovered[lineIndex] = false),
          child: Container(
            height: 40,
            margin: const EdgeInsets.symmetric(vertical: 10),
            child: ListView.builder(
              controller: _controllers[lineIndex],
              scrollDirection: Axis.horizontal,
              itemCount: chips.length * 4,
              itemBuilder: (context, index) {
                final originalIndex = index % chips.length;
                return _buildChipItem(chips[originalIndex], lineIndex, index);
              },
            ),
          ),
        );
      }),
    );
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
              ? const Color(0xFF61007D)
              : const Color(0xff6A6A6A),
        );
      case 'club':
        return null;
      case 'enterprise':
        return null;
      default:
        return null;
    }
  }
}
