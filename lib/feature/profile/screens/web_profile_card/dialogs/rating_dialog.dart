import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';

class RatingDialog extends StatefulWidget {

  const RatingDialog({
    Key? key,
  }) : super(key: key);

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  int _rating = 0;
  final List<String> _selectedTags = [];
  final TextEditingController _feedbackController = TextEditingController();

  final List<String> _tags = [
    'Spotless Job',
    'Above Expectations',
    'Professional',
    'Fast',
    'Efficient',
    'Hygienic',
  ];

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        backgroundColor: Colors.white,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              constraints: BoxConstraints(
                maxWidth: MediaQuery.of(context).size.width > 800 ? 500 : MediaQuery.of(context).size.width * 0.9,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Booking #21938',
                        style: appTextTheme.titleMedium?.copyWith(
                          color:AppColors.primary,
                        ),
                      ),
                      Text(
                        "23 Jun",
                        style: appTextTheme.labelMedium?.copyWith(
                          color: const Color(0xFF6A6A6A),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Text(
                        'You rated',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Row(
                        children: List.generate(
                          5,
                              (index) => const Padding(
                            padding: EdgeInsets.only(right: 8.0),
                            child: Icon(
                              Icons.star,
                              size: 32,
                              color: Color(0xFF61007D),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _feedbackController.text.isNotEmpty
                        ? _feedbackController.text
                        : 'Forem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicit udin lacus, ut interdum tellus elit sed risus. Maecenas eget condimentum velit, sit amet feugiat lectus. Class aptent taciti sociosqu ad litora torquent per conubia nostra, per',
                    style: appTextTheme.labelMedium?.copyWith(
                      color: const Color(0xFF6A6A6A),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        'Thank you for your sweet words!',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                       Text(
                        '♥️',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color:Colors.red,
                        ),
                      ),

                    ],
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              top: -40,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  child: const Icon(Icons.close, size: 24),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 0.0,
      backgroundColor: Colors.white,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            constraints: BoxConstraints(
              maxWidth: screenWidth > 800 ? 500 : screenWidth * 0.9,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Booking #21938',
                      style: appTextTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    Text(
                      "23 Jun",
                      style: appTextTheme.labelMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Rate your experience',
                      style: appTextTheme.bodyMedium?.copyWith(
                        color: const Color(0xFF6A6A6A),
                      ),
                    ),
                    const SizedBox(width: 8,),
                    Row(
                      children: List.generate(
                        5,
                            (index) => Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: Icon(
                            index < _rating ? Icons.star : Icons.star_outline,
                            size: 32,
                            color: _rating > 0 ? AppColors.primary : const Color(0xFFD9D9D9),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'What did you like the most?',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF6A6A6A),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _tags.map((tag) {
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
                          horizontal: 8,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.1) : const Color(0xFFEBEBEB),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          tag,
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: isSelected ? AppColors.primary : const Color(0xFF6A6A6A),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    hintText: 'Tell us more about your experience...',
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
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      _showSuccessDialog();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF61007D),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Submit',
                      style: appTextTheme.displayMedium?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: -40,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 24),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
