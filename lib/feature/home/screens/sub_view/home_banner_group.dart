import 'package:bookmytask/feature/home/screens/sub_view/featured_task.dart';
import 'package:bookmytask/feature/home/screens/sub_view/testimonial_section_data.dart';
import 'package:bookmytask/feature/home/screens/sub_view/video_banner.dart';
import 'package:flutter/material.dart';
import '../../models/home_data_model.dart';
import '../../models/enum/home_section_enum.dart';

class HomeBannerGroup extends StatelessWidget {
  const HomeBannerGroup({required this.isDesktop, required this.homeData, super.key});
  final HomeDataModel homeData;
  final bool isDesktop;
  
  static bool _hasBeenRendered = false;

  @override
  Widget build(BuildContext context) {
    // Only render once to prevent repetition
    if (_hasBeenRendered) {
      return const SizedBox.shrink();
    }
    _hasBeenRendered = true;
    
    final sections = homeData.sections ?? [];
    final activeSections = sections.where((section) => section.isActive == true).toList();
    
    // Find the three banner sections
    final testimonialSection = activeSections.firstWhere(
      (section) => section.type == HomeSectionEnum.testimonialCarousel,
      orElse: () => activeSections.first,
    );
    final videoBannerSection = activeSections.firstWhere(
      (section) => section.type == HomeSectionEnum.videoBanner,
      orElse: () => activeSections.first,
    );
    final featuredTaskSection = activeSections.firstWhere(
      (section) => section.type == HomeSectionEnum.featuredTasks,
      orElse: () => activeSections.first,
    );
    

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 121),
      child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TestimonialSectionData(section: testimonialSection, isDesktop: isDesktop),
                HomeVideoBanner(isDesktop: isDesktop, section: videoBannerSection),
                FeaturedTask(section: featuredTaskSection, isDesktop: isDesktop),
              ],
            ),
    );
  }
}
