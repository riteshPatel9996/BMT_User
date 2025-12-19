import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/profile/provider/get_user_package_bookings_provider.dart';
import 'package:bookmytask/feature/profile/provider/get_user_service_bookings_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/constants/prefs_keys.dart';
import '../../../../../core/provider/shared_prefs_provider.dart';
import '../../../../task/providers/fetch_booking_confirmed.dart';
import '../../../repository/profile_repository.dart';
import '../../../model/rating_model.dart';

class RatingModelSheet extends StatefulWidget {
  final int bookingId;
  bool? isPackage;
  int? taskmanId;

  RatingModelSheet({
    super.key,
    required this.bookingId,
    this.isPackage = false,
    this.taskmanId,
  });

  @override
  State<RatingModelSheet> createState() => _RatingModelSheetState();
}

class _RatingModelSheetState extends State<RatingModelSheet> {
  late DraggableScrollableController _dragController;

  @override
  void initState() {
    super.initState();
    _dragController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _dragController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktopView = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    double initialSize = keyboardHeight > 0 ? 0.75 : 0.5;
    double maxSize = keyboardHeight > 0 ? 0.85 : 0.94;
    double minSize = keyboardHeight > 0 ? 0.6 : 0.4;

    if (isDesktopView) {
      return CommonWebModalSheet(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.35,
          height: MediaQuery.of(context).size.height * 0.48,
          child: RatingDetails(
            scrollController: ScrollController(),
            dragController: _dragController,
            bookingId: widget.bookingId,
            isPackage: widget.isPackage,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: DraggableScrollableSheet(
          controller: _dragController,
          initialChildSize: initialSize,
          minChildSize: minSize,
          maxChildSize: maxSize,
          snap: true,
          snapSizes: keyboardHeight > 0
              ? [minSize, initialSize, maxSize]
              : [0.4, 0.5, 0.94],
          builder: (context, scrollController) {
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -28,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 12),
                      width: 48,
                      height: 8,
                      decoration: BoxDecoration(
                        color: const Color(0xffEBEBEB),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),
                ),
                RatingDetails(
                  scrollController: scrollController,
                  dragController: _dragController,
                  bookingId: widget.bookingId,
                  isPackage: widget.isPackage,
                  taskmanId: widget.taskmanId,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class RatingDetails extends ConsumerStatefulWidget {
  RatingDetails({
    this.scrollController,
    this.dragController,
    required this.bookingId,
    this.isPackage,
    this.taskmanId,
    super.key,
  });

  final ScrollController? scrollController;
  final DraggableScrollableController? dragController;
  final int bookingId;
  bool? isPackage;
  int? taskmanId;
  @override
  ConsumerState<RatingDetails> createState() => _RatingDialogDetailsState();
}

class _RatingDialogDetailsState extends ConsumerState<RatingDetails> {
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);
  final TextEditingController _feedbackController = TextEditingController();
  final FocusNode _feedbackFocusNode = FocusNode();

  int _rating = 0;
  final List<String> _selectedTags = [];

  final List<String> positiveRatingTags = [
    'Spotless Job',
    'Above Expectations',
    'Professional',
    'Fast',
    'Efficient',
    'Hygienic',
  ];

  final List<String> negativeRatingTags = [
    'Late arrival',
    'Unprepared',
    'Unsatisfactory work',
    'Slow',
    'Took too long',
    'Got expensive',
  ];

  List<String> get _currentTags {
    return (_rating >= 3 || _rating == 0)
        ? positiveRatingTags
        : negativeRatingTags;
  }

  String get _tagSectionTitle {
    return (_rating >= 3 || _rating == 0)
        ? 'What did you like the most?'
        : 'How can we improve?';
  }

  @override
  void initState() {
    super.initState();
    _feedbackFocusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (_feedbackFocusNode.hasFocus) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          widget.dragController?.animateTo(
            0.78,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    } else {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          widget.dragController?.animateTo(
            0.4,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    _feedbackFocusNode.dispose();
    super.dispose();
  }

  void _toggleTag(String tag) {
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
    });
  }

  void _setRating(int rating) {
    setState(() {
      _rating = rating;
      _selectedTags.clear();
    });
  }

  Future<void> _submitRating() async {
    if (_rating == 0) return;

    _isLoading.value = true;

    try {
      final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
      final rating = RatingModel(
        rating: _rating,
        userId: userId,
        bookingId: widget.isPackage == true ? null : widget.bookingId,
        packageBookingId: widget.isPackage == true ? widget.bookingId : null,
        taskmanId: widget.taskmanId,
        quickOptions: _selectedTags,
        description: _feedbackController.text.isNotEmpty
            ? _feedbackController.text
            : null,
      );

      final result = await ref.read(profileRepositoryProvider).provideFeedback(rating);

      result.fold(
        (failure) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error submitting rating: ${failure.message}')),
            );
          }
        },
        (response) {
          if (mounted) {
            ref.invalidate(fetchAllServiceBookingProfileProvider);
            ref.invalidate(getUserPackageBookingsApiProvider);
            ref.invalidate(userServiceBookingsProvider);
            Navigator.of(context).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thank you for your feedback!'),
                backgroundColor: AppColors.primary,
              ),
            );
          }
        },
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting rating: $e')),
        );
      }
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16), topRight: Radius.circular(16)),
        color: Colors.white,
      ),
      child: Padding(
        padding: kIsWeb ? EdgeInsets.zero : const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text('Booking #${widget.bookingId}',
                      style: appTextTheme.titleMedium
                          ?.copyWith(color: AppColors.primary)),
                ),
                kIsWeb ? const SizedBox.shrink() : InkWell(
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
            Row(
              children: [
                Flexible(
                  child: Text('Rate your experience',
                      style: appTextTheme.bodyMedium
                          ?.copyWith(color: AppColors.secondary)),
                ),
                horizontalSpaceSmall,
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: List.generate(5, (index) {
                    return GestureDetector(
                      onTap: () => _setRating(index + 1),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 4.0),
                        child: Icon(
                          index < _rating
                              ? Icons.star
                              : Icons.star_border_outlined,
                          size: 32,
                          color: index < _rating
                              ? const Color(0xffFF9800)
                              : AppColors.thirdColor,
                        ),
                      ),
                    );
                  }),
                )
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: widget.scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    verticalSpaceMedium,
                    Text(_tagSectionTitle,
                        style: appTextTheme.bodyMedium
                            ?.copyWith(color: AppColors.secondary)),
                    verticalSpaceRegular,
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _currentTags.map((tag) {
                        final isSelected = _selectedTags.contains(tag);
                        return InkWell(
                          onTap: () => _toggleTag(tag),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : const Color(0xFFEBEBEB),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.secondary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    verticalSpaceMedium,
                    CustomHintTextField(
                      controller: _feedbackController,
                      focusNode: _feedbackFocusNode,
                      maxLines: 4,
                      richHint: RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'Tell us more about your experience...\n',
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: AppColors.secondary,
                              ),
                            ),
                            TextSpan(
                              text:
                                  '(optional but you would make our day if you told us)',
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: AppColors.thirdColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    ValueListenableBuilder<bool>(
                      valueListenable: _isLoading,
                      builder: (context, isLoading, child) {
                        return Container(
                          margin: const EdgeInsets.only(top: 24),
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: (_rating > 0 &&
                                    _selectedTags.isNotEmpty &&
                                    !isLoading)
                                ? _submitRating
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6B2C91),
                              disabledBackgroundColor: Colors.grey[300],
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              elevation: 0,
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                    ),
                                  )
                                : Text('Submit',
                                    style: appTextTheme.bodyMedium
                                        ?.copyWith(color: Colors.white)),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomHintTextField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final int maxLines;
  final Widget richHint;
  final EdgeInsetsGeometry contentPadding;
  final BoxDecoration? decoration;

  const CustomHintTextField({
    super.key,
    required this.controller,
    required this.richHint,
    this.focusNode,
    this.maxLines = 1,
    this.contentPadding = const EdgeInsets.all(16),
    this.decoration,
  });

  @override
  State<CustomHintTextField> createState() => _CustomHintTextFieldState();
}

class _CustomHintTextFieldState extends State<CustomHintTextField> {
  bool _showHint = true;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_handleTextChange);
  }

  void _handleTextChange() {
    setState(() {
      _showHint = widget.controller.text.isEmpty;
    });
  }

  @override
  void dispose() {
    widget.controller.removeListener(_handleTextChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: widget.decoration ??
          BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
      child: Stack(
        alignment: Alignment.topLeft,
        children: [
          if (_showHint)
            Padding(
              padding: widget.contentPadding,
              child: widget.richHint,
            ),
          TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            maxLines: widget.maxLines,
            style: appTextTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
            ),
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: widget.contentPadding,
            ),
          ),
        ],
      ),
    );
  }
}

class RatingDialog extends StatelessWidget {
  RatingDialog({required this.bookingId, this.isPackage = false, super.key});
  final int bookingId;
  bool? isPackage;
  @override
  Widget build(BuildContext context) {
    return CommonWebModalSheet(
        child: RatingDetails(
      bookingId: bookingId,
      isPackage: isPackage,
    ));
  }
}
