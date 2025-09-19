enum HomeSectionEnum {
  videoBanner('VIDEO_BANNER'),
  featuredTasks('FEATURED_TASKS'),
  testimonialCarousel('TESTIMONIAL_CAROUSEL'),
  dynamicDiscountedServices('DYNAMIC_DISCOUNTED_SERVICES'),
  staticInteriorSection('STATIC_INTERIOR_SECTION'),
  infoChips('INFO_CHIPS'),
  aggregatedServiceList('AGGREGATED_SERVICE_LIST'),
  curatedServiceList('CURATED_SERVICE_LIST'),
  enterpriseOnlyDynamicDiscountedServices('ENTERPRISE_ONLY_DYNAMIC_DISCOUNTED_SERVICES');

  const HomeSectionEnum(this.value);
  final String value;

  static HomeSectionEnum? fromString(String value) {
    for (HomeSectionEnum type in HomeSectionEnum.values) {
      if (type.value == value) return type;
    }
    return null;
  }
}
