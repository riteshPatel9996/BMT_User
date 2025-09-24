import 'package:bookmytask/feature/home/screens/sub_view/testimonial_section_data.dart';
import 'package:bookmytask/feature/home/screens/sub_view/video_banner.dart';
import 'package:bookmytask/feature/home/widgets/animated_text_carousel.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/utility/design_utility.dart';
import '../../models/enum/home_section_enum.dart';
import '../../models/home_data_model.dart';
import 'discount_service_section.dart';
import 'featured_task.dart';
import 'info_chips_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({required this.homeData, super.key});
  final HomeDataModel homeData;

  @override
  Widget build(BuildContext context) {
    final sections = homeData.sections ?? [];

    return Column(
      children: sections
          .where((section) => section.isActive == true)
          .map((section) => buildSectionWidget(section, context))
          .toList(),
    );
  }

  Widget buildSectionWidget(HomeSectionModel section, BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    switch (section.type) {
      case HomeSectionEnum.videoBanner:
        return Column(
          children: [
            HomeVideoBanner(
              section: section,
              isDesktop: isDesktop,
            ),
            verticalSpace48,
          ],
        );

      case HomeSectionEnum.featuredTasks:
        return Column(
          children: [
            FeaturedTask(section: section, isDesktop: isDesktop),
            verticalSpace48,
          ],
        );

      case HomeSectionEnum.testimonialCarousel:
        return Column(
          children: [
            TestimonialSectionData(section: section, isDesktop: isDesktop),
            verticalSpace48,
          ],
        );

      case HomeSectionEnum.dynamicDiscountedServices:
        return Column(
          children: [
            const DiscountServicesSection(),
            verticalSpace48,
          ],
        );
      case HomeSectionEnum.infoChips:
        return Column(
          children: [
            AnimatedTextCarousel(
              isMobileDevice: isMobile,
              isTablet: isTablet,
            ),
            verticalSpace48,
            InfoChipsSection(section: section),
          ],
        );

      case HomeSectionEnum.staticInteriorSection:
      // return InteriorSection(section: section);

      case HomeSectionEnum.aggregatedServiceList:
      // return AggregatedServicesSection(section: section);

      case HomeSectionEnum.curatedServiceList:
      // return CuratedServicesSection(section: section);

      case HomeSectionEnum.enterpriseOnlyDynamicDiscountedServices:
      // return EnterpriseServicesSection(section: section);

      default:
        return const SizedBox.shrink(); // Unknown section type
    }
  }
}
