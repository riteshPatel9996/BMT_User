import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../../core/constants/prefs_keys.dart';
import '../../../../../core/provider/shared_prefs_provider.dart';
import '../../../repository/profile_repository.dart';
import '../../../model/rating_model.dart';

class RatingDialog extends StatelessWidget {
  final int bookingId;
  final String bookingDate;
  
  const RatingDialog({
    super.key,
    required this.bookingId,
    required this.bookingDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.8,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.5, 0.8, 0.94],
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
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              RatingDialogDetails(
                scrollController: scrollController,
                bookingId: bookingId,
                bookingDate: bookingDate,
              ),
            ],
          );
        },
      ),
    );
  }
}

class RatingDialogDetails extends ConsumerStatefulWidget {
  const RatingDialogDetails({
    required this.scrollController,
    required this.bookingId,
    required this.bookingDate,
    super.key,
  });
  
  final ScrollController scrollController;
  final int bookingId;
  final String bookingDate;

  @override
  ConsumerState<RatingDialogDetails> createState() => _RatingDialogDetailsState();
}

class _RatingDialogDetailsState extends ConsumerState<RatingDialogDetails> {
  final ValueNotifier<bool> _isLoading = ValueNotifier<bool>(false);
  final TextEditingController _feedbackController = TextEditingController();
  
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
    return _rating >= 3 ? positiveRatingTags : negativeRatingTags;
  }

  String get _tagSectionTitle {
    return _rating >= 3 ? 'What did you like the most?' : 'How can we improve?';
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitRating() async {
    if (_rating == 0) return;

    _isLoading.value = true;
    
    try {
      final userId = ref.read(prefsProvider).getString(PrefKeys.userId);
      final rating = RatingModel(
        rating: _rating,
        userId: userId,
        bookingId: widget.bookingId,
        taskmanId: 1, // As specified in requirements
        quickOptions: _selectedTags,
        description: _feedbackController.text.isNotEmpty ? _feedbackController.text : null,
      );

      await ref.read(profileRepositoryProvider).addRating(rating);
      
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you for your feedback!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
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
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Booking #${widget.bookingId}',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  widget.bookingDate,
                  style: appTextTheme.labelMedium?.copyWith(
                    color: const Color(0xFF6A6A6A),
                  ),
                ),
              ],
            ),
            verticalSpaceMedium,
            
            // Rating Section
            Text(
              'Rate your experience',
              style: appTextTheme.bodyMedium?.copyWith(
                color: const Color(0xFF6A6A6A),
              ),
            ),
            verticalSpaceSmall,
            Row(
              children: List.generate(
                5,
                (index) => GestureDetector(
                  onTap: () {
                    setState(() {
                      _rating = index + 1;
                      _selectedTags.clear(); // Clear tags when rating changes
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(
                      index < _rating ? Icons.star : Icons.star_border,
                      size: 32,
                      color: _rating > 0
                          ? AppColors.primary
                          : const Color(0xFFD9D9D9),
                    ),
                  ),
                ),
              ),
            ),
            
            // Tags Section (only show if rating is given)
            if (_rating > 0) ...[
              verticalSpaceMedium,
              Text(
                _tagSectionTitle,
                style: appTextTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF6A6A6A),
                ),
              ),
              verticalSpaceSmall,
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _currentTags.map((tag) {
                  final isSelected = _selectedTags.contains(tag);
                  return InkWell(
                    onTap: () {
                      setState(() {
                        if (isSelected) {
                          _selectedTags.remove(tag);
                        } else {
                          _selectedTags.add(tag);
                        }
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : const Color(0xFFEBEBEB),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        tag,
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: isSelected
                              ? Colors.white
                              : const Color(0xFF6A6A6A),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            
            // Feedback Section
            if (_rating > 0) ...[
              verticalSpaceMedium,
              TextField(
                controller: _feedbackController,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'Tell us more about your experience...\n(optional but you would make our day if you told us)',
                  hintStyle: appTextTheme.labelMedium?.copyWith(
                    color: const Color(0xFF6A6A6A),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: AppColors.primary),
                  ),
                ),
              ),
            ],
            
            const Spacer(),
            
            // Submit Button
            if (_rating > 0)
              ValueListenableBuilder<bool>(
                valueListenable: _isLoading,
                builder: (context, isLoading, _) {
                  return SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton(
                      onPressed: isLoading ? null : _submitRating,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : Text(
                              'Submit',
                              style: appTextTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}



//
// class RatingDialog extends StatefulWidget {
//   const RatingDialog({
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   State<RatingDialog> createState() => _RatingDialogState();
// }
//
// class _RatingDialogState extends State<RatingDialog> {
//   int _rating = 0;
//   final List<String> _selectedTags = [];
//   final TextEditingController _feedbackController = TextEditingController();
//
//   final List<String> positiveRatingTags = [
//     'Spotless Job',
//     'Above Expectations',
//     'Professional',
//     'Fast',
//     'Efficient',
//     'Hygienic',
//   ];
//
//   final List<String> negativeRatingTags = [
//     'Late arrival',
//     'Unprepared',
//     'Unsatisfactory work',
//     'Slow',
//     'Took to long',
//     'Got expensive',
//   ];
//
//   void _showSuccessDialog() {
//     showDialog(
//         context: context,
//         builder: (context) {
//           return CommonWebModalSheet(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       'Booking #21938',
//                       style: appTextTheme.titleMedium?.copyWith(
//                         color: AppColors.primary,
//                       ),
//                     ),
//                     Text(
//                       "23 Jun",
//                       style: appTextTheme.labelMedium?.copyWith(
//                         color: const Color(0xFF6A6A6A),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   children: [
//                     Text(
//                       'You rated',
//                       style: appTextTheme.bodyMedium?.copyWith(
//                         color: AppColors.primary,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Row(
//                       children: List.generate(
//                         5,
//                             (index) => const Padding(
//                           padding: EdgeInsets.only(right: 8.0),
//                           child: Icon(
//                             Icons.star,
//                             size: 32,
//                             color: Color(0xFF61007D),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 24),
//                 Text(
//                   _feedbackController.text.isNotEmpty
//                       ? _feedbackController.text
//                       : 'Forem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicit udin lacus, ut interdum tellus elit sed risus. Maecenas eget condimentum velit, sit amet feugiat lectus. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per',
//                   style: appTextTheme.labelMedium?.copyWith(
//                     color: const Color(0xFF6A6A6A),
//                   ),
//                 ),
//                 const SizedBox(height: 24),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Thank you for your sweet words!',
//                       style: appTextTheme.bodyMedium?.copyWith(
//                         color: AppColors.primary,
//                       ),
//                     ),
//                     Text(
//                       '♥️',
//                       style: appTextTheme.bodyMedium?.copyWith(
//                         color: Colors.red,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           );
//         });
//   }
//
//   @override
//   void dispose() {
//     _feedbackController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     return CommonWebModalSheet(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Booking #21938',
//                 style: appTextTheme.titleMedium?.copyWith(
//                   color: AppColors.primary,
//                 ),
//               ),
//               Text(
//                 "23 Jun",
//                 style: appTextTheme.labelMedium?.copyWith(
//                   color: const Color(0xFF6A6A6A),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             children: [
//               Text(
//                 'Rate your experience',
//                 style: appTextTheme.bodyMedium?.copyWith(
//                   color: const Color(0xFF6A6A6A),
//                 ),
//               ),
//               const SizedBox(
//                 width: 8,
//               ),
//               Row(
//                 children: List.generate(
//                   5,
//                       (index) => Padding(
//                     padding: const EdgeInsets.only(right: 8.0),
//                     child: Icon(
//                       index < _rating ? Icons.star : Icons.star_outline,
//                       size: 32,
//                       color: _rating > 0
//                           ? AppColors.primary
//                           : const Color(0xFFD9D9D9),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'What did you like the most?',
//             style: appTextTheme.bodyMedium?.copyWith(
//               color: const Color(0xFF6A6A6A),
//             ),
//           ),
//           const SizedBox(height: 16),
//           Wrap(
//             spacing: 8,
//             runSpacing: 8,
//             children: positiveRatingTags.map((tag) {
//               final isSelected = _selectedTags.contains(tag);
//               return InkWell(
//                 onTap: () {
//                   setState(() {
//                     if (isSelected) {
//                       _selectedTags.remove(tag);
//                     } else {
//                       _selectedTags.add(tag);
//                     }
//                   });
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 8,
//                     vertical: 8,
//                   ),
//                   decoration: BoxDecoration(
//                     color: isSelected
//                         ? AppColors.primary.withOpacity(0.1)
//                         : const Color(0xFFEBEBEB),
//                     borderRadius: BorderRadius.circular(5),
//                   ),
//                   child: Text(
//                     tag,
//                     style: appTextTheme.headlineSmall?.copyWith(
//                       color: isSelected
//                           ? AppColors.primary
//                           : const Color(0xFF6A6A6A),
//                     ),
//                   ),
//                 ),
//               );
//             }).toList(),
//           ),
//           const SizedBox(height: 24),
//           TextField(
//             controller: _feedbackController,
//             maxLines: 4,
//             decoration: InputDecoration(
//               hintText: 'Tell us more about your experience...',
//               hintStyle: appTextTheme.labelMedium?.copyWith(
//                 color: const Color(0xFF6A6A6A),
//               ),
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(8),
//                 borderSide: BorderSide(color: AppColors.primary),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           SizedBox(
//             width: double.infinity,
//             height: 48,
//             child: ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 _showSuccessDialog();
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF61007D),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//               ),
//               child: Text(
//                 'Submit',
//                 style: appTextTheme.displayMedium?.copyWith(
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
