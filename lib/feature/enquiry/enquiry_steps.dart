enum DeliveryEnquirySteps {
  confidential,
  smallParcelWeight,
  bigParcelWeight,
  allParcelWeight,
  parcelType,
  pickUpPoint,
  pointReview,
  deliveryPoint,
  additionalDeliveryPoint,
  rearrangePoints;

  static List<DeliveryEnquirySteps> steps(int flowId) {
    switch (flowId) {
      case 1: // Small Parcel delivery flow
        return [
          smallParcelWeight,
          parcelType,
          pickUpPoint,
          deliveryPoint,
          pointReview,
        ];
      case 2: // Big Parcel delivery flow
        return [
          bigParcelWeight,
          parcelType,
          pickUpPoint,
          deliveryPoint,
          pointReview,
        ];
      case 3: // Confidential delivery flow
        return [
          confidential,
          allParcelWeight,
          parcelType,
          pickUpPoint,
          deliveryPoint,
          pointReview,
        ];
      default:
        return [];
    }
  }
}

enum SignageMaintenanceEnquirySteps {
  signageDetails,
  signageType,
  servicesRequired,
  signageImage,
}

enum CarpentryEnquirySteps {
  furnitureCategory,
  furnitureType,
  premiseStatus,
  referenceMedia,
  tellUsMore,
  selectDateTime,
}

enum PlumbingEnquirySteps {
  chooseYourSpace,
  usingWaterPurifier,
  qualityTested,
  demonstrationMode,
  selectDateTime,
}

enum ElectricalEnquirySteps {
  chooseYourSpace,
  premiseArea,
  controlAndAutomateActivities,
  premiseStatus,
  selectDateTime,
}

enum GardeningEnquirySteps {
  servicesRequired,
  chooseYourSpace,
  greenscapeDescription,
  referenceMedia,
  dedicatedTime,
  tellUsMore,
  selectDateTime,
}

enum ChefAHomeEnquirySteps {
  foodPreference,
  eventType,
  mealType,
  selectCuisine,
  numberOfPeople,
  selectDateTime,
}

enum HdCleaningEnquirySteps {
  propertyType,
  propertyState,
  propertySize;
}
