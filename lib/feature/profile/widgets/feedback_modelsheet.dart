import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/common_model_sheet.dart';

class FeedbackModelSheet extends StatefulWidget {
  const FeedbackModelSheet({super.key});

  static Future<void> show(BuildContext context) {
    final isDesktop = !ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    
    if (isDesktop) {
      // Show as dialog for web/desktop
      return showDialog<void>(
        context: context,
        builder: (BuildContext context) => const FeedbackModelSheet(),
      );
    } else {
      // Show as bottom sheet for mobile/tablet
      return showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: const FeedbackModelSheet(),
        ),
      );
    }
  }

  @override
  State<FeedbackModelSheet> createState() => _FeedbackModelSheetState();
}

class _FeedbackModelSheetState extends State<FeedbackModelSheet> with TickerProviderStateMixin {
  String? selectedFeedbackType;
  final TextEditingController _messageController = TextEditingController();
  final FocusNode _messageFocusNode = FocusNode();
  bool _isDropdownExpanded = false;
  late AnimationController _animationController;
  late List<Animation<double>> _itemAnimations;
  final List<String> feedbackTypes = [
    'Task Service Related',
    'BMT Club Membership',
    'Customer Support',
    'Taskman Experience',
    'Booking Process',
    'Something Else',
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1000), // Increased duration for slower animation
      vsync: this,
    );
    _itemAnimations = List.generate(
      feedbackTypes.length,
      (index) => Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _animationController,
          curve: Interval(
            index * 0.15, // Increased stagger delay for slower appearance
            (index + 1) * 0.15,
            curve: Curves.easeOut,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageFocusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownExpanded = !_isDropdownExpanded;
    });

    if (_isDropdownExpanded) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  void _selectFeedbackType(String type) {
    setState(() {
      selectedFeedbackType = type;
      _isDropdownExpanded = false;
    });
    _animationController.reverse();
  }

  Widget _buildContent(bool isDesktop) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "We'd love to hear from you!",
              style: appTextTheme.titleMedium?.copyWith(
                color: AppColors.primary,
              ),
            ),
            if (!isDesktop)
              InkWell(
                onTap: () {
                  Navigator.pop(context);
                },
                child: const Icon(
                  Icons.cancel,
                  color: AppColors.secondary,
                  size: 30,
                ),
              ),
          ],
        ),
        verticalSpaceRegular,
        Text(
          "Your feedback helps us serve you better. \nTell us how your experience was. The good, the bad, the messy, we're all ears.",
          style: appTextTheme.headlineSmall?.copyWith(
            color: AppColors.secondary,
          ),
        ),
        verticalSpaceRegular,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.thirdColor),
                borderRadius: BorderRadius.circular(8),
              ),
              child: InkWell(
                onTap: _toggleDropdown,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          selectedFeedbackType ?? "What is this feedback about?",
                          style: appTextTheme.bodySmall?.copyWith(
                            color: AppColors.secondary
                          ),
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isDropdownExpanded ? 0.5 : 0.0,
                        duration: const Duration(milliseconds: 500),
                        child: Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              height: _isDropdownExpanded ? null : 0,
              margin: EdgeInsets.only(top: _isDropdownExpanded ? 4 : 0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: _isDropdownExpanded
                  ? Column(
                      children: feedbackTypes.asMap().entries.map((entry) {
                        final index = entry.key;
                        final type = entry.value;
                        final isSelected = selectedFeedbackType == type;
                        final animation = _itemAnimations[index];

                        return AnimatedBuilder(
                          animation: animation,
                          builder: (context, child) {
                            return Transform.translate(
                              offset: Offset(0, 30 * (1 - animation.value)),
                              child: Opacity(
                                opacity: animation.value,
                                child: InkWell(
                                  onTap: () => _selectFeedbackType(type),
                                  child: Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                                    decoration: BoxDecoration(
                                      color: isSelected ? AppColors.primary : Colors.transparent,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border(
                                        bottom: index < feedbackTypes.length - 1
                                            ? BorderSide(color: Colors.grey.shade200)
                                            : BorderSide.none,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            type,
                                            style: appTextTheme.bodySmall?.copyWith(
                                              color: isSelected ? Colors.white : AppColors.secondary,
                                            ),
                                          ),
                                        ),
                                        if (isSelected)
                                          const Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 18,
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      }).toList(),
                    )
                  : null,
            ),
          ],
        ),
        verticalSpaceRegular,
        TextField(
          controller: _messageController,
          focusNode: _messageFocusNode,
          maxLines: 4,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.all(16),
            hintText: "Leave your message here",
            hintStyle: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.thirdColor,
            ),
            alignLabelWithHint: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.thirdColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.thirdColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.thirdColor, ),
            ),
          ),
          style: appTextTheme.headlineSmall?.copyWith(
            color: AppColors.secondary,
          ),
        ),
        verticalSpaceRegular,
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _submitFeedback,
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: isDesktop ? 8 : 0),
              child: Text(
                "Send Feedback",
                style: appTextTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = !ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    
    final content = isDesktop
        ? SizedBox(
            width: screenWidth * 0.5,
            height: screenHeight * 0.5,
            child: SingleChildScrollView(
              child: _buildContent(isDesktop),
            ),
          )
        : _buildContent(isDesktop);
    
    // Use CommonWebModalSheet for desktop, CommonBottomSheet for mobile
    if (isDesktop) {
      return CommonWebModalSheet(
        child: content,
      );
    } else {
      return CommonBottomSheet(
        child: content,
      );
    }
  }

  void _submitFeedback() {
    if (selectedFeedbackType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a feedback type'),
          backgroundColor: Colors.orange.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please enter your message'),
          backgroundColor: Colors.orange.shade600,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for your feedback!'),
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
    Navigator.of(context).pop();
  }

}
