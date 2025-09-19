import 'package:bookmytask/feature/home/screens/view/discount_service_section.dart';
import 'package:bookmytask/feature/home/screens/view/testimonial_section_data.dart';
import 'package:bookmytask/feature/home/screens/view/video_banner.dart';
import 'package:flutter/material.dart';
import '../../../../core/utility/design_utility.dart';
import '../../models/enum/home_section_enum.dart';
import '../../models/home_data_model.dart';
import 'featured_task.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({required this.homeData, super.key});
  final HomeDataModel homeData;

  @override
  Widget build(BuildContext context) {
    final sections = homeData.sections ?? [];

    return Column(
      children: sections
          .where((section) => section.isActive == true)
          .map((section) => buildSectionWidget(section))
          .toList(),
    );
  }

  Widget buildSectionWidget(HomeSectionModel section) {
    switch (section.type) {
      case HomeSectionEnum.videoBanner:
        return Column(
          children: [
            HomeVideoBanner(section: section),
            verticalSpace48,
          ],
        );

      case HomeSectionEnum.featuredTasks:
        return Column(
          children: [
            FeaturedTask(section: section),
            verticalSpace48,
          ],
        );

      case HomeSectionEnum.testimonialCarousel:
        return Column(
          children: [
            TestimonialSectionData(section: section),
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

      case HomeSectionEnum.staticInteriorSection:
      // return InteriorSection(section: section);

      case HomeSectionEnum.infoChips:
      // return InfoChipsSection(section: section);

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
