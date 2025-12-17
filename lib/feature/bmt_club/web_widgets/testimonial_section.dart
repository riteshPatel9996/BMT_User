import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/constants/paths.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import 'package:flutter/foundation.dart';
import '../../../core/utility/design_utility.dart';
import '../../../core/widgets/gradient_text_widget.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TestimonialSection extends StatefulWidget {

  const TestimonialSection({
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
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
    TestimonialData(
      text: 'Jorem ipsum dolor sit amet, consectetur adipiscing elit. Etiam eu turpis molestie, dictum est a, mattis tellus. Sed dignissim, metus nec fringilla accumsan, risus sem sollicitudin lacus, ut interdum tellus elit sed risus. Maecenas eget con',
      author: 'Divya K',
      role: 'BMT Club member',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Column(
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: double.infinity),
              height: isMobile ? 180: isTablet ?190 : 200,
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: (testimonials.length / (isMobile ? 1 : isTablet ? 2 : 3)).ceil(),
                itemBuilder: (context, pageIndex) {
                  final startIndex = pageIndex * (isMobile ? 1 : isTablet ? 2 : 3);
                  return Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (int i = 0; i < (isMobile ? 1 : isTablet ? 2 : 3); i++)
                        if (startIndex + i < testimonials.length)
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 16 : isTablet ? 18 : 20,
                              ),
                              child: _buildTestimonialCard(
                                testimonials[startIndex + i], 
                                isMobile, 
                                isTablet
                              ),
                            ),
                          ),
                    ],
                  );
                },
              ),
            ),
            verticalSpaceMedium,
            // Pagination indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < (testimonials.length / (isMobile ? 1 : isTablet ? 2 : 3)).ceil(); i++)
                  GestureDetector(
                    onTap: () {
                      _pageController.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      height: 16,
                      width: 16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color:  AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: i == _currentPage
                          ? Container(
                              margin: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary,
                              ),
                            )
                          : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTestimonialCard(TestimonialData testimonial, bool isMobile, bool isTablet) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            5,
            (index) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: SvgPicture.asset(
                SvgPaths.gradientStar,
                height: 20,
              ),
            ),
          ),
        ),
        verticalSpaceMedium,
        Expanded(
          child: RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: appTextTheme.headlineSmall?.copyWith(
                color: Colors.white,
                fontSize: isMobile ? 14 : isTablet ? 15 : 16,
              ),
              children: [
                TextSpan(text: testimonial.text),
                TextSpan(
                  text: ' read more',
                  style: appTextTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    decoration: TextDecoration.underline,
                    fontSize: isMobile ? 14 : isTablet ? 15 : 16,
                  ),
                ),
              ],
            ),
          ),
        ),
    verticalSpaceRegular,
        GradientText(
          text:  testimonial.author,
          style: appTextTheme.displayMedium?.copyWith(
            fontSize: isMobile
                ? 18
                : isTablet
                ? 20
                : 24,
          ) ?? TextStyle(fontSize: kIsWeb ? 20 : 20.sp, height: 1.2),
          gradientColors: const [
            Color(0xffFFEA75),
            Color(0xffFEE66C),
            Color(0xffFDD84E),
            Color(0xffF8AF3C),
            Color(0xffBD7611),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
        verticalSpaceRegular,
        GradientText(
          text:  testimonial.role,
          style: appTextTheme.titleSmall?.copyWith(
            fontSize: isMobile
                ? 12
                : 14,
          ) ?? TextStyle(fontSize: kIsWeb ? 20 : 20.sp, height: 1.2),
          gradientColors: const [
            Color(0xffFFEA75),
            Color(0xffFEE66C),
            Color(0xffFDD84E),
            Color(0xffF8AF3C),
            Color(0xffBD7611),
          ],
          stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
        ),
      ],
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