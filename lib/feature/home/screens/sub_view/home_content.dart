import 'package:bookmytask/feature/home/screens/sub_view/testimonial_section_data.dart';
import 'package:bookmytask/feature/home/screens/sub_view/video_banner.dart';
import 'package:bookmytask/feature/home/widgets/animated_text_carousel.dart';
import 'package:bookmytask/feature/home/widgets/demand_task_widget.dart';
import 'package:bookmytask/feature/home/widgets/service_category_bar.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/material.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../../core/utility/design_utility.dart';
import '../../models/enum/home_section_enum.dart';
import '../../models/home_data_model.dart';
import 'aggregated_services_section.dart';
import 'discount_service_section.dart';
import 'featured_task.dart';
import 'info_chips_section.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({required this.homeData, super.key});
  final HomeDataModel homeData;

  @override
  Widget build(BuildContext context) {
    final sections = homeData.sections ?? [];
    final activeSections = sections.where((section) => section.isActive == true).toList();
    
    
    final curatedSections = activeSections.where((section) => section.type == HomeSectionEnum.curatedServiceList).toList();
    
    if (curatedSections.length > 1) {
      debugPrint('DUPLICATE DETECTED! Found ${curatedSections.length} CURATED_SERVICE_LIST sections:');
      for (int i = 0; i < curatedSections.length; i++) {
        debugPrint('  Section $i: "${curatedSections[i].title}" (ID: ${curatedSections[i].id})');
      }
    }
    
    return Column(
      children: activeSections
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
            DiscountServicesSection(),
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
            verticalSpace48,
            // const ServiceCategoryBar(),
            // verticalSpaceMedium,
          ],
        );

      case HomeSectionEnum.staticInteriorSection:
      // return InteriorSection(section: section);

      case HomeSectionEnum.aggregatedServiceList:
       return Column(
         children: [
           AggregatedServicesSection(section: section),
           verticalSpaceMedium
         ],
       );

      case HomeSectionEnum.curatedServiceList:
        if (section.title != "Tasks in demand") {
          debugPrint('Skipping section: "${section.title}"');
          return const SizedBox.shrink();
        }
        
        return Column(
          children: [
            DemandTaskWidget(
                services: section.items
                        ?.map((item) {
                          final data = item.data;
                          if (data == null) return ServiceModel();
                          
                          final service = data.service ?? ServiceModel();
                          
                          return ServiceModel(
                            id: data.serviceId ?? service.id,
                            name: service.name,
                            description: service.description,
                            imageUrl: service.imageUrl,
                            price: service.price,
                            startingPrice: service.startingPrice,
                            discountType: service.discountType,
                            discountValue: service.discountValue,
                            finalPrice: service.finalPrice,
                            membershipName: service.membershipName,
                            pricingType: service.pricingType,
                            createdAt: service.createdAt,
                            updatedAt: service.updatedAt,
                            categories: service.categories,
                            categoryIds: service.categories?.cast<int>(),
                            unitType: service.unitType,
                            unitQuantity: service.unitQuantity,
                            avgDurationBookingDetails: service.avgDurationBookingDetails,
                            enabled: service.enabled,
                            isHappyHour: service.isHappyHour,
                            happyHourDiscount: service.happyHourDiscount,
                          );
                        })
                        .toList() ??
                    []),
            verticalSpaceMedium,
          ],
        );
      // return CuratedServicesSection(section: section);

      case HomeSectionEnum.enterpriseOnlyDynamicDiscountedServices:
      // return EnterpriseServicesSection(section: section);

      default:
        return const SizedBox.shrink(); // Unknown section type
    }
  }
}
