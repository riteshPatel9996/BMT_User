import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';

class TestimonialSection extends StatefulWidget {
  final double maxWidth;

  const TestimonialSection({
    required this.maxWidth,
    super.key,
  });

  @override
  State<TestimonialSection> createState() => _TestimonialSectionState();
}

class _TestimonialSectionState extends State<TestimonialSection> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<TestimonialData> testimonials = [
    TestimonialData(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'member',
    ),
    TestimonialData(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'member',
    ),
    TestimonialData(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'member',
    ),
    TestimonialData(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'member',
    ),
    TestimonialData(
      text: 'Lorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'member',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 250,
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() {
                  _currentPage = index;
                });
              },
              itemCount: testimonials.length,
              itemBuilder: (context, index) {
                return _buildTestimonialCard(testimonials[index]);
              },
            ),
          ),
          verticalSpaceMedium,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              testimonials.length,
              (index) => GestureDetector(
                onTap: () {
                  _pageController.animateToPage(
                    index,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                  );
                },
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF6A6A6A),
                      width: 2,
                    ),
                  ),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _currentPage == index
                          ? Colors.white
                          : Colors.transparent,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestimonialCard(TestimonialData testimonial) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      constraints: BoxConstraints(maxWidth: widget.maxWidth * 0.4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              5,
              (index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: SvgPicture.asset(
                  SvgPaths.starIcon,
                  height: 20,
                  color: const Color(0xFFFFEA75),
                ),
              ),
            ),
          ),
          verticalSpaceMedium,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: appTextTheme.titleMedium?.copyWith(
                color: Colors.white,
               
              ),
              children: [
                TextSpan(text: testimonial.text),
                TextSpan(
                  text: ' read more',
                  style: appTextTheme.titleMedium?.copyWith(
                    color: const Color(0xFFFFEA75),
                    decoration: TextDecoration.underline,
                    decorationColor: const Color(0xFFFFEA75),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceMedium,
          Text(
            testimonial.author,
            style: appTextTheme.titleMedium?.copyWith(
              fontSize: 18,
              foreground: Paint()
                ..shader = const LinearGradient(
                  colors: [
                    Color(0xffFFEA75),
                    Color(0xffFEE66C),
                    Color(0xffFDD84E),
                    Color(0xffF8AF3C),
                    Color(0xffBD7611),
                  ],
                  stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                ).createShader(
                  const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                ),
            ),
          ),
          verticalSpaceSmall,
          RichText(
            text: TextSpan(
              text: 'BMT Club ',
              style: appTextTheme.titleSmall?.copyWith(
                color: Colors.white,
                fontSize: 12,
              ),
              children: [
                TextSpan(
                  text: testimonial.role,
                  style: appTextTheme.titleSmall?.copyWith(
                    foreground: Paint()
                      ..shader = const LinearGradient(
                        colors: [
                          Color(0xffFFEA75),
                          Color(0xffFEE66C),
                          Color(0xffFDD84E),
                          Color(0xffF8AF3C),
                          Color(0xffBD7611),
                        ],
                        stops: [0.0, 0.25, 0.5, 0.75, 1.0],
                      ).createShader(
                        const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0),
                      ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class TestimonialData {
  final String text;
  final String author;
  final String role;

  TestimonialData({
    required this.text,
    required this.author,
    required this.role,
  });
}