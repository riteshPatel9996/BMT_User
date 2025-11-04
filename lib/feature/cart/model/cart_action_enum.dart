enum CartAction {
  get,
  addService,
  addPackage,
  addPackageService,
  removeService,
  addAddon,
  removeAddon,
  updateAddon,
  updateCartInfo,
  clear,
  duplicatePackageBooking,
  duplicateServiceBooking;

  String get value {
    switch (this) {
      case CartAction.get:
        return 'get';
      case CartAction.addService:
        return 'add_service';
      case CartAction.addPackage:
        return 'add_package';
      case CartAction.addPackageService:
        return 'add_package_service';
      case CartAction.removeService:
        return 'remove_service';
      case CartAction.addAddon:
        return 'add_addon';
      case CartAction.removeAddon:
        return 'remove_addon';
      case CartAction.updateAddon:
        return 'update_addon';
      case CartAction.updateCartInfo:
        return 'update_cart_info';
      case CartAction.clear:
        return 'clear';
      case CartAction.duplicatePackageBooking:
        return 'duplicate_package_booking';
      case CartAction.duplicateServiceBooking:
        return 'duplicate_service_booking';
    }
  }

  static CartAction? fromValue(String value) {
    switch (value) {
      case 'get':
        return CartAction.get;
      case 'add_service':
        return CartAction.addService;
      case 'add_package':
        return CartAction.addPackage;
      case 'add_package_service':
        return CartAction.addPackageService;
      case 'remove_service':
        return CartAction.removeService;
      case 'add_addon':
        return CartAction.addAddon;
      case 'remove_addon':
        return CartAction.removeAddon;
      case 'update_addon':
        return CartAction.updateAddon;
      case 'update_cart_info':
        return CartAction.updateCartInfo;
      case 'clear':
        return CartAction.clear;
      case 'duplicate_package_booking':
        return CartAction.duplicatePackageBooking;
      case 'duplicate_service_booking':
        return CartAction.duplicateServiceBooking;
      default:
        return null;
    }
  }
}