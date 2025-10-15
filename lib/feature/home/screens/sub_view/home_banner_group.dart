import 'package:bookmytask/core/utility/design_utility.dart';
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

  @override
  Widget build(BuildContext context) {
    
    final sections = homeData.sections ?? [];
    final activeSections = sections.where((section) => section.isActive == true).toList();
    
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
    

    return SingleChildScrollView(
      clipBehavior: Clip.none,
      scrollDirection: Axis.horizontal,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 121),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TestimonialSectionData(section: testimonialSection,),
                  horizontalSpaceMedium,
                  HomeVideoBanner(isDesktop: isDesktop, section: videoBannerSection),
                  horizontalSpaceMedium,
                  FeaturedTask(section: featuredTaskSection, isDesktop: isDesktop),
                ],
              ),
      ),
    );
  }
}
