import 'package:bookmytask/feature/home/screens/sub_view/home_banner_group.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/utility/design_utility.dart';
import '../../models/enum/home_section_enum.dart';
import '../../models/home_data_model.dart';
import '../../widgets/animated_text_carousel.dart';
import '../../widgets/membership_card.dart';
import 'aggregated_services_section.dart';
import 'discount_service_section.dart';
import 'info_chips_section.dart';

class HomeContentWeb extends StatelessWidget {
  const HomeContentWeb({required this.homeData, super.key});
  final HomeDataModel homeData;

  @override
  Widget build(BuildContext context) {
    final sections = homeData.sections ?? [];
    final activeSections = sections.where((section) => section.isActive == true).toList();
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    
    final hasBannerSections = activeSections.any((section) =>
        section.type == HomeSectionEnum.videoBanner ||
        section.type == HomeSectionEnum.featuredTasks ||
        section.type == HomeSectionEnum.testimonialCarousel);
    
    List<Widget> children = [];
    
    if (hasBannerSections) {
      children.add(HomeBannerGroup(homeData: homeData, isDesktop: isDesktop));
    }
    
    for (final section in activeSections) {
      final widget = buildSectionWidget(section, context);
      if (widget is! SizedBox || (widget as SizedBox).height != 0) {
        children.add(widget);
      }
    }
    return Column(children: children);
  }

  Widget buildSectionWidget(HomeSectionModel section, BuildContext context) {
    final isDesktop = ResponsiveBreakpoints.of(context).largerThan(TABLET);
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    switch (section.type) {
      case HomeSectionEnum.videoBanner:
      case HomeSectionEnum.featuredTasks:
      case HomeSectionEnum.testimonialCarousel:
        return const SizedBox.shrink();

      case HomeSectionEnum.dynamicDiscountedServices:
        final hasData = section.items != null && section.items!.isNotEmpty;

        return Column(
          children: [
            verticalSpaceLarge120,
            Padding(
              padding:
              const EdgeInsets.symmetric(horizontal: 16),
              child: AnimatedTextCarousel(
                isMobileDevice: isMobile,
                isTablet: isTablet,
              ),
            ),
            verticalSpaceLarge120,
            if(hasData) ...[
              DiscountServicesSection(),
              // verticalSpaceLarge120,
              // const MembershipCard(),
              verticalSpaceLarge120,
            ]
          ],
        );

      case HomeSectionEnum.infoChips:
        return Column(
          children: [
            InfoChipsSection(section: section),
            verticalSpaceLarge120,
          ],
        );

      case HomeSectionEnum.staticInteriorSection:
      // return InteriorSection(section: section);

      case HomeSectionEnum.aggregatedServiceList:
      return Column(
        children: [
          AggregatedServicesSection(section: section),
          verticalSpaceLarge120,
        ],
      );

      case HomeSectionEnum.curatedServiceList:
      // return CuratedServicesSection(section: section);

      case HomeSectionEnum.enterpriseOnlyDynamicDiscountedServices:
      // return EnterpriseServicesSection(section: section);

      default:
        return const SizedBox.shrink(); // Unknown section type
    }
  }
}
