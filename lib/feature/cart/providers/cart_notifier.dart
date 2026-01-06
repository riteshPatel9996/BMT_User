import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import '../../../core/router/app_router.gr.dart';
import '../../../core/utility/common_bar_model_sheet.dart';
import '../repository/cart_repository.dart';
import '../model/add_cart_item_model.dart';
import '../model/cart_model.dart';
import '../addons/model/addon_model.dart';
import '../addons/provider/addon_provider.dart';
import '../providers/fetch_cart_provider.dart';
import '../cart_screen.dart';
import '../addons/addon_screen.dart';
import '../widgets/category_conflict_dialog.dart';
import '../../task/widgets/dynamic_questionnaire.dart';
import '../../task/models/service_model.dart';
import '../../task/providers/questionnaire_provider.dart';
import '../../../core/widgets/common_model_sheet.dart';

/// Cart state for managing loading and error states
class CartState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const CartState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  CartState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return CartState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

/// Comprehensive cart notifier that handles all cart operations
class CartNotifier extends StateNotifier<CartState> {
  final Ref ref;
  bool _isResolvingConflict = false;
  bool _isAddonScreenOpen = false;

  CartNotifier(this.ref) : super(const CartState());

  CartRepository get _cartRepository => ref.read(cartRepositoryProvider);

  // ============================================================================
  // SERVICE OPERATIONS
  // ============================================================================

  /// Add service or package to cart
  Future<void> addToCart({
    required ServiceModel service,
    required BuildContext context,
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking = false,
    int? optionId,
    bool isFromTaskDetails = false,
    List<InputAddon>? preSelectedAddons,
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
    bool isFromHome = false,
  }) async {
    try {
      // Check if user is in guest mode and show signup popup
      // CASE 1: Service with pre-selected addons (from addon screen or detail screen)
      // preSelectedAddons can be:
      // - null: addons not shown yet, will check and show addon screen if needed
      // - empty list []: addons were shown but none selected, skip addon screen
      // - non-empty list: addons were selected, skip addon screen
      if (preSelectedAddons != null) {
        final hasConflict = await _checkCartConflict(service, context, isPackageServiceBooking: isPackageServiceBooking, packageId: packageId);
        if (hasConflict != true) {
          return; // User cancelled or returned false
        }
        
        await _addToCartInternal(
          service: service,
          context: context,
          questionOptionId: optionId,
          addons: preSelectedAddons,
          packageId: packageId,
          packageBookingId: packageBookingId,
          isPackageServiceBooking: isPackageServiceBooking,
          isFromQuestionnaire: isFromQuestionnaire,
          isFromAddonScreen: isFromAddonScreen,
        );
        return;
      }

      // CASE 2: Service needs dynamic questionnaire
      // For package service bookings, still show questionnaire if QUESTION_BASED
      bool needsDynamicQuestions = (service.pricingType == "QUESTION_BASED" ||
              (service.type == "PACKAGE" && service.packageSubtype == "LINKED_TO_SERVICE")) &&
          optionId == null;

      if (needsDynamicQuestions) {
        _showDynamicQuestionnaireFlow(
          service, 
          context, 
          packageId, 
          packageBookingId, 
          isPackageServiceBooking,
        );
        return;
      }

      // CASE 3: Service has addons available (only if not coming from addon flow)
      // Skip addon check for packages - packages should not have addons
      bool isPackage = service.type == "PACKAGE";
      bool hasAddons = false;
      bool serviceAlreadyExists = false;
      
      if (!isPackage) {
        hasAddons = await _checkIfServiceHasAddons(service);
        
        // Check if service already exists in cart using proper async pattern
        final cartResult = await _cartRepository.getCart();
        if (cartResult.isRight()) {
          final cart = cartResult.getOrElse(() => CartResponseModel());
          if (cart.cart != null) {
            serviceAlreadyExists = cart.cart!.serviceItems.any((item) => item.serviceId == service.id);
          }
        }
      }
      
      // If service has addons and doesn't already exist in cart, show addon screen
      // BUT skip if:
      // - Coming from task details (addons handled there)
      // - Service already exists in cart
      // - Coming from home questionnaire (addons already selected)
      // Note: If addons are displayed in detail screen, preSelectedAddons will be empty list (not null)
      // which is handled in CASE 1, so this won't be reached
      if (hasAddons && !isFromTaskDetails && !serviceAlreadyExists && !(isFromQuestionnaire && isFromHome)) {
        _showAddonSelectionFlow(service, context, packageId, packageBookingId, isPackageServiceBooking, optionId, isFromQuestionnaire: isFromQuestionnaire);
        return;
      }
      
      // If service already exists, skip addon screen and go directly to cart
      if (serviceAlreadyExists) {
        // Close any open modal sheets first
        Navigator.of(context).popUntil((route) => route.isFirst);
        context.router.push(const CartScreenRoute());
        return;
      }

      // CASE 4: Direct service - check conflicts and add to cart immediately
      final hasConflict = await _checkCartConflict(service, context, isPackageServiceBooking: isPackageServiceBooking, packageId: packageId);
      if (hasConflict != true) {
        return; // User cancelled or returned false
      }
      
      await _addToCartInternal(
        service: service,
        context: context,
        questionOptionId: optionId,
        packageId: packageId,
        packageBookingId: packageBookingId,
        isPackageServiceBooking: isPackageServiceBooking,
        isFromQuestionnaire: isFromQuestionnaire,
        isFromAddonScreen: isFromAddonScreen,
      );

    } catch (e) {
      // Let the calling page handle error display
      rethrow;
    }
  }

  /// Check if service has addons available
  Future<bool> _checkIfServiceHasAddons(ServiceModel service) async {
    try {
      final addOns = await ref.read(addOnsProvider(service.id ?? 0).future);
      return addOns.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Check for cart conflicts and show dialog if needed
  Future<bool?> _checkCartConflict(ServiceModel service, BuildContext context, {bool isPackageServiceBooking = false, int? packageId}) async {
    try {
      // Prevent infinite loops during conflict resolution
      if (_isResolvingConflict) {
        return true;
      }

      // Get current cart data using proper async pattern
      final cartResult = await _cartRepository.getCart();
      if (!cartResult.isRight()) {
        // If cart fetch fails, allow adding to cart (no conflict)
        return true;
      }
      
      final cart = cartResult.getOrElse(() => CartResponseModel());
      if (cart.cart == null) {
        // No cart data, no conflict
        return true;
      }

      final cartData = cart.cart!;
      final hasServices = cartData.serviceItems.isNotEmpty;
      final hasPackage = cartData.packageData != null;
      final isAddingPackage = service.type == "PACKAGE" || isPackageServiceBooking;

      // Check for conflicts
      if (hasServices && isAddingPackage) {
        // Cart has services, trying to add package
        _isResolvingConflict = true;
        final result = await _showConflictDialog(
          context: context,
          currentType: 'services',
          currentName: _getServiceCategoryName(cartData.serviceItems),
          newType: 'package',
          newName: service.name ?? 'Package',
          conflictType: 'service_package_conflict',
        );
        _isResolvingConflict = false;
        return result;
      } else if (hasPackage && !isAddingPackage) {
        // Cart has package, trying to add service
        _isResolvingConflict = true;
        final result = await _showConflictDialog(
          context: context,
          currentType: 'package',
          currentName: cartData.packageData?.name ?? 'Package',
          newType: 'services',
          newName: service.name ?? 'Service',
          conflictType: 'package_service_conflict',
        );
        _isResolvingConflict = false;
        return result;
      } else if (hasPackage && isAddingPackage) {
        // Cart has package, trying to add another package
        // Check if it's the same package (no conflict) or different package (conflict)
        final currentPackageId = cartData.packageData?.id;
        final addingPackageId = packageId ?? service.id;
        
        if (currentPackageId == addingPackageId) {
          // Same package - no conflict, allow adding with addons
          return true;
        } else {
          // Different package - show conflict dialog
          _isResolvingConflict = true;
          final result = await _showConflictDialog(
            context: context,
            currentType: 'package',
            currentName: cartData.packageData?.name ?? 'Package',
            newType: 'package',
            newName: service.name ?? 'Package',
            conflictType: 'package_package_conflict',
          );
          _isResolvingConflict = false;
          return result;
        }
      }

      // No conflict
      return true;
    } catch (e) {
      // On error, allow adding to cart
      _isResolvingConflict = false;
      return true;
    }
  }

  /// Show conflict dialog
  Future<bool?> _showConflictDialog({
    required BuildContext context,
    required String currentType,
    required String currentName,
    required String newType,
    required String newName,
    required String conflictType,
  }) async {
    return await CategoryConflictDialog.show(
      context,
      currentCategoryName: currentName,
      newCategoryName: newName,
      conflictType: conflictType,
    );
  }

  /// Get service category name for display
  String _getServiceCategoryName(List<ServiceItemDetail> services) {
    if (services.isEmpty) return 'Services';
    
    final categories = services.map((s) => s.service.categories.name).toSet();
    if (categories.length == 1) {
      return categories.first;
    } else {
      return '${categories.length} different categories';
    }
  }

  /// Show dynamic questionnaire flow
  void _showDynamicQuestionnaireFlow(
    ServiceModel service, 
    BuildContext context, 
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking, {
    List<InputAddon>? addonsFromHome,
    bool isFromHome = false,
  }) async {
    
    int serviceIdToUse = service.id!;
    String serviceNameToUse = service.name ?? '-';

    // For linked to service packages, fetch the actual service ID
    if (service.type == "PACKAGE" && service.packageSubtype == "LINKED_TO_SERVICE") {
      try {
        serviceIdToUse = await ref.read(fetchServiceIdForPackageProvider(service.id!).future);
        print('Linked service package - using service ID: $serviceIdToUse');
      } catch (e) {
        print('Error fetching service ID for package: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading package details: $e')),
        );
        return;
      }
    }

    if (kIsWeb) {
      showDialog(
        context: context,
        builder: (context) => CommonWebModalSheet(
          child: IntrinsicWidth(
            child: IntrinsicHeight(
              child: DynamicQuestionnaireWidget(
                service: service,
                serviceName: serviceNameToUse,
                serviceId: serviceIdToUse,
                packageId: packageId,
                packageBookingId: packageBookingId,
                addonsFromHome: addonsFromHome,
                isFromHome: isFromHome,
              ),
            ),
          ),
        ),
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) =>
            CommonBottomSheet(
          child: DynamicQuestionnaireWidget(
            service: service,
            serviceName: serviceNameToUse,
            serviceId: serviceIdToUse,
            packageId: packageId,
            packageBookingId: packageBookingId,
            addonsFromHome: addonsFromHome,
            isFromHome: isFromHome,
          ),
        ),
      );
    }
  }

  void showDynamicQuestionnaireFromHome({
    required ServiceModel service,
    required BuildContext context,
    int? packageId,
    List<InputAddon>? addonsFromHome,
  }) {
    _showDynamicQuestionnaireFlow(
      service,
      context,
      packageId,
      null, // packageBookingId
      false, // isPackageServiceBooking
      addonsFromHome: addonsFromHome,
      isFromHome: true,
    );
  }

  /// Show dynamic questionnaire from category (isFromHome: false)
  void showDynamicQuestionnaireFromCategory({
    required ServiceModel service,
    required BuildContext context,
    int? packageId,
  }) {
    _showDynamicQuestionnaireFlow(
      service,
      context,
      packageId,
      null, // packageBookingId
      false, // isPackageServiceBooking
      addonsFromHome: null,
      isFromHome: false,
    );
  }

  /// Show addon selection flow
  void _showAddonSelectionFlow(
    ServiceModel service, 
    BuildContext context, 
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking,
    int? optionId, {
    bool isFromQuestionnaire = false,
  }) {
    // Prevent opening multiple addon screens
    if (_isAddonScreenOpen) {
      return;
    }
    
    _isAddonScreenOpen = true;
    
    // Close questionnaire if coming from questionnaire flow
    if (isFromQuestionnaire) {
      Navigator.of(context).pop();
    }
    
    if (kIsWeb) {
      showDialog(
        context: context,
        builder: (context) => CommonWebModalSheet(
          child: AddonScreenModelSheet(
            service: service,
            isYourTaskList: false,
            packageId: packageId,
            packageBookingId: packageBookingId,
            isPackageServiceBooking: isPackageServiceBooking,
            optionId: optionId,
          ),
        ),
      ).then((_) {
        _isAddonScreenOpen = false;
      });
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (context) => AddonScreenModelSheet(
          service: service,
          isYourTaskList: false,
          packageId: packageId,
          packageBookingId: packageBookingId,
          isPackageServiceBooking: isPackageServiceBooking,
          optionId: optionId,
        ),
      ).then((_) {
        _isAddonScreenOpen = false;
      });
    }
  }

  /// Internal method to add service/package to cart
  Future<void> _addToCartInternal({
    required ServiceModel service,
    required BuildContext context,
    int? questionOptionId,
    List<InputAddon>? addons,
    int? packageId,
    int? packageBookingId,
    bool isPackageServiceBooking = false,
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
  }) async {
    try {
      if (isPackageServiceBooking) {
        await _addPackageServiceToCart(
          packageBookingId ?? 0,
          packageId,
          service.id,
          questionOptionId,
          service.id,
          addons,
          context,
          isFromQuestionnaire: isFromQuestionnaire,
          isFromAddonScreen: isFromAddonScreen,
        );
      } else if (service.type == "PACKAGE") {
        await _addPackageToCart(
          packageId ?? service.id ?? 0,
          context,
          questionOptionId: questionOptionId,
          addons: addons,
          isFromQuestionnaire: isFromQuestionnaire,
          isFromAddonScreen: isFromAddonScreen,
        );
      } else {
        await _addRegularServiceToCart(
          service,
          context,
          questionOptionId: questionOptionId,
          addons: addons,
          isFromQuestionnaire: isFromQuestionnaire,
          isFromAddonScreen: isFromAddonScreen,
        );
      }
    } catch (e) {
      rethrow;
    }
  }

  /// Add regular service to cart
  Future<void> _addRegularServiceToCart(
    ServiceModel service,
    BuildContext context, {
    int? questionOptionId,
    List<InputAddon>? addons,
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
  }) async {
    final result = await _cartRepository.addServiceToCart(
      serviceId: service.id ?? 0,
      questionOptionId: questionOptionId,
      addons: addons,
    );
    _handleCartApiResponse(result, context, "add service", isFromQuestionnaire: isFromQuestionnaire, isFromAddonScreen: isFromAddonScreen);
  }

  /// Add package to cart
  Future<void> _addPackageToCart(
    int packageId,
    BuildContext context, {
    int? questionOptionId,
    List<InputAddon>? addons,
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
  }) async {
    final result = await _cartRepository.addPackageToCart(
      packageId: packageId,
      selectedServiceOptionId: questionOptionId,
      addons: addons,
    );
    _handleCartApiResponse(result, context, "add package", isFromQuestionnaire: isFromQuestionnaire, isFromAddonScreen: isFromAddonScreen);
  }

  /// Add package service to cart
  Future<void> _addPackageServiceToCart(
    int packageBookingId,
    int? packageId,
    int? packageServiceId,
    int? selectedServiceOptionId,
    int? serviceId,
    List<InputAddon>? addons,
    BuildContext context, {
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
  }) async {
    final result = await _cartRepository.addPackageServiceToCart(
      packageId: packageId,
      packageBookingId: packageBookingId,
      packageServiceId: packageServiceId,
      selectedServiceOptionId: selectedServiceOptionId,
      addons: addons,
    );
    _handleCartApiResponse(result, context, "add package service", isFromQuestionnaire: isFromQuestionnaire, isFromAddonScreen: isFromAddonScreen);
  }

  // ============================================================================
  // ADDON OPERATIONS
  // ============================================================================

  /// Open addon screen for editing existing service addons
  Future<void> openAddonScreen({
    required ServiceItemDetail item,
    required BuildContext context,
  }) async {
    try {
      // Check if this is a package - packages should not have addons
      final isPackage = item.service.name.toLowerCase().contains('package') && 
                       !item.service.name.toLowerCase().contains('service');
      
      if (isPackage) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Packages do not support addons'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 2),
          ),
        );
        return;
      }

      // Get current addons for this service from the cart using proper async pattern
      final cartResult = await _cartRepository.getCart();
      if (!cartResult.isRight()) {
        throw Exception("Error loading cart: ${cartResult.fold((l) => l.message, (r) => 'Unknown error')}");
      }
      
      final cart = cartResult.getOrElse(() => CartResponseModel());
      final serviceAddons = cart.cart?.addons?.where((addon) => addon.serviceId == item.serviceId).toList() ?? [];
      final availableAddons = await ref.read(addOnsProvider(item.serviceId).future);

      // Prepare current addon data for the addon screen
      final currentAddons = <AddOnModel>[];
      final currentAddonSelections = <int, dynamic>{};

      // Map cart addons to AddOnModel format
      for (final cartAddon in serviceAddons) {
        final addOnModel = availableAddons.firstWhere(
              (available) => available.id == cartAddon.id,
          orElse: () => AddOnModel(
            id: cartAddon.id,
            serviceId: cartAddon.serviceId,
            name: 'Add-on ${cartAddon.id}',
            description: '',
            pricingModel: 'DIRECT',
          ),
        );

        currentAddons.add(addOnModel);
        _setupAddonSelections(addOnModel, cartAddon, currentAddonSelections);
      }

      if (kIsWeb) {
        await showDialog<Map<String, dynamic>>(
          context: context,
          builder: (context) => CommonWebModalSheet(
            child: AddonScreenModelSheet(
              service: ServiceModel(
                id: item.serviceId,
                name: item.service.name,
                description: item.service.description,
              ),
              isYourTaskList: true,
              currentAddons: currentAddons,
              currentAddonSelections: currentAddonSelections,
              packageId: null,
              packageBookingId: null,
              isPackageServiceBooking: false,
              optionId: null,
            ),
          ),
        );
      } else {
        await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => AddonScreenModelSheet(
            service: ServiceModel(
              id: item.serviceId,
              name: item.service.name,
              description: item.service.description,
            ),
            isYourTaskList: true,
            currentAddons: currentAddons,
            currentAddonSelections: currentAddonSelections,
            packageId: null,
            packageBookingId: null,
            isPackageServiceBooking: false,
            optionId: null,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error opening addon editor: $e')),
      );
    }
  }

  /// Setup addon selections based on cart addon data
  void _setupAddonSelections(AddOnModel addOnModel, AddonDetail cartAddon, Map<int, dynamic> currentAddonSelections) {
    final addonType = addOnModel.addonType;
    switch (addonType) {
      case AddonType.countBased:
        if (cartAddon.count != null && cartAddon.count! > 0) {
          currentAddonSelections[cartAddon.id] = {'count': cartAddon.count};
        }
        break;
      case AddonType.typeBased:
        if (cartAddon.selectedTypeId != null) {
          final pricingDetail = addOnModel.pricingDetails?.firstWhere(
                (detail) => detail.optionId == cartAddon.selectedTypeId,
            orElse: () => PricingDetail(),
          );
          if (pricingDetail?.optionName != null) {
            currentAddonSelections[cartAddon.id] = {
              'selectedOptionId': pricingDetail!.optionName,
            };
          }
        }
        break;
      case AddonType.direct:
      default:
        currentAddonSelections[cartAddon.id] = {};
        break;
    }
  }

  /// Smart addon management - compares available vs cart addons
  Future<void> manageAddonsForService({
    required int serviceId,
    required List<AddOnModel> selectedAddons,
    required Map<int, dynamic> addonSelections,
    required BuildContext context,
  }) async {
    try {

      // Get current cart data using proper async pattern
      final cartResult = await _cartRepository.getCart();
      if (!cartResult.isRight()) {
        throw Exception("Error loading cart: ${cartResult.fold((l) => l.message, (r) => 'Unknown error')}");
      }
      
      final cart = cartResult.getOrElse(() => CartResponseModel());
      // Get current addons for this service from cart
      final currentServiceAddons = cart.cart?.addons?.where((addon) => addon.serviceId == serviceId).toList() ?? [];
      final currentAddonIds = currentServiceAddons.map((a) => a.id).toSet();

      // Track all operations to wait for completion
      final List<Future<void>> operations = [];

      // Process each selected addon
      for (final addon in selectedAddons) {
        final addonId = addon.id!;
        final selectionData = addonSelections[addonId];
        
        if (await _shouldProcessAddon(addon, selectionData)) {
          final inputAddon = _createInputAddon(addon, selectionData, serviceId);
          
          if (currentAddonIds.contains(addonId)) {
            // Check if addon data actually changed before updating
            final currentAddon = currentServiceAddons.firstWhere((a) => a.id == addonId);
            if (_hasAddonChanged(currentAddon, inputAddon)) {
              operations.add(_updateAddon(inputAddon, context));
            }
          } else {
            // ADD: New addon
            operations.add(_addAddon(inputAddon, context));
          }
        }
      }

      // REMOVE: Check for addons that were removed
      for (final currentAddon in currentServiceAddons) {
        final addonId = currentAddon.id;
        final isStillSelected = selectedAddons.any((addon) => addon.id == addonId);
        
        if (!isStillSelected) {
          operations.add(_removeAddon(addonId, context));
        }
      }  
      // Wait for all operations to complete
      if (operations.isNotEmpty) {
        await Future.wait(operations);
      }

      // Invalidate cart provider to refresh UI
      ref.invalidate(fetchCartProvider);
      
      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Addons updated successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error updating addons: $e')),
      );
    }
  }

  /// Determine if addon should be processed based on its type and selection
  Future<bool> _shouldProcessAddon(AddOnModel addon, dynamic selectionData) async {
    final addonType = addon.addonType;
    
    switch (addonType) {
      case AddonType.countBased:
        final count = selectionData?['count'] as int? ?? 0;
        return count > 0;
      case AddonType.typeBased:
        final selectedOptionName = selectionData?['selectedOptionId'] as String?;
        return selectedOptionName != null;
      case AddonType.multipleServices:
        final selectedServiceIds = selectionData?['selectedServiceIds'] as List<int>? ?? [];
        return selectedServiceIds.isNotEmpty;
      case AddonType.direct:
      default:
        return true; // Direct addons are processed if they're in the selected list
    }
  }

  /// Create InputAddon from AddOnModel and selection data
  InputAddon _createInputAddon(AddOnModel addon, dynamic selectionData, int serviceId) {
    final addonType = addon.addonType;
    int? count;
    int? selectedTypeId;
    int? selectedQuestionOptionId;

    switch (addonType) {
      case AddonType.countBased:
        count = selectionData?['count'] as int?;
        break;
      case AddonType.typeBased:
        final selectedOptionName = selectionData?['selectedOptionId'] as String?;
        if (selectedOptionName != null) {
          final pricingDetail = addon.pricingDetails?.firstWhere(
            (detail) => detail.optionName == selectedOptionName,
            orElse: () => PricingDetail(),
          );
          selectedTypeId = pricingDetail?.optionId;
        }
        break;
      case AddonType.multipleServices:
        // Handle multiple services case
        break;
      case AddonType.direct:
      default:
        // No additional data needed for direct addons
        break;
    }

    final inputAddon = InputAddon(
      id: addon.id!,
      serviceId: serviceId,
      selectedTypeId: selectedTypeId,
      count: count,
      selectedQuestionOptionId: selectedQuestionOptionId,
    );
    return inputAddon;
  }

  /// Check if addon data has changed between current and new
  bool _hasAddonChanged(AddonDetail currentAddon, InputAddon newAddon) {
    return currentAddon.count != newAddon.count ||
           currentAddon.selectedTypeId != newAddon.selectedTypeId ||
           currentAddon.selectedQuestionOptionId != newAddon.selectedQuestionOptionId;
  }

  /// Add addon to cart
  Future<void> _addAddon(InputAddon addon, BuildContext context) async {
    final result = await _cartRepository.addAddonToCart(addon: addon);
    _handleCartApiResponse(result, context, "add addon", shouldNavigateToCart: false);
  }

  /// Update addon in cart
  Future<void> _updateAddon(InputAddon addon, BuildContext context) async {
    final result = await _cartRepository.updateAddonInCart(addon: addon);
    _handleCartApiResponse(result, context, "update addon", shouldNavigateToCart: false);
  }

  /// Remove addon from cart
  Future<void> _removeAddon(int addonId, BuildContext context) async {
    final result = await _cartRepository.removeAddonFromCart(addonId: addonId);
    _handleCartApiResponse(result, context, "remove addon", shouldNavigateToCart: false);
  }

  /// Public method: Add a package service to cart directly
  Future<void> addPackageServiceToCart({
    required BuildContext context,
    required int packageBookingId,
    int? packageServiceId,
    int? packageId,
    int? selectedServiceOptionId,
    List<InputAddon>? addons,
    bool navigateToCart = true,
  }) async {
    final result = await _cartRepository.addPackageServiceToCart(
      packageBookingId: packageBookingId,
      packageId: packageId,
      packageServiceId: packageServiceId,
      selectedServiceOptionId: selectedServiceOptionId,
      addons: addons,
    );

    _handleCartApiResponse(
      result,
      context,
      "add package service",
      shouldNavigateToCart: navigateToCart,
    );
  }

  // ============================================================================
  // RESPONSE HANDLING
  // ============================================================================

  /// Handle API response with proper error handling and navigation
  void _handleCartApiResponse<T>(
    dynamic result,
    BuildContext context,
    String operationType, {
    bool shouldNavigateToCart = true,
    bool isFromQuestionnaire = false,
    bool isFromAddonScreen = false,
  }) {
    result.fold(
      (failure) {
        final message = failure.message ?? '';
        if (message.contains("Service already exists") || 
            message.contains("SERVICE_ALREADY_EXISTS")) {

          ref.invalidate(fetchCartProvider);
          if (shouldNavigateToCart) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Service already in cart! Taking you to your cart.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            context.router.push(const CartScreenRoute());
          }
        } else {
          if (message.contains("Addon is required")) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Please select addon options before adding to cart'),
                backgroundColor: Colors.orange,
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed $operationType: ${failure.message}')),
            );
          }
        }
      },
      (success) {
        ref.invalidate(fetchCartProvider);
        
        // Close any open modals/sheets before navigating
        if (shouldNavigateToCart) {
          Navigator.of(context).popUntil((route) => route.isFirst || route.settings.name == '/');
          
          // Then navigate to cart
          context.router.push(const CartScreenRoute());

        } else {
          // Close questionnaire sheet if coming from questionnaire
          if (isFromQuestionnaire) {
            Navigator.of(context).pop();
          }
          
          // Close addon screen if coming from addon screen
          if (isFromAddonScreen) {
            Navigator.of(context).pop();
          }
        }
      },
    );
  }

  void clearState() {
    state = const CartState();
  }
}

final cartNotifierProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  return CartNotifier(ref);
});