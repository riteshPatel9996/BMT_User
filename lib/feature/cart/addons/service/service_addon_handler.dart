import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../model/addon_model.dart';
import '../provider/addon_provider.dart';

/// ServiceAddonHandler: Centralized business logic for handling all addon operations
/// This class manages addon selection, validation, transformation, and state management
class ServiceAddonHandler extends ChangeNotifier {
  final WidgetRef ref;
  final int? serviceId;
  final int? optionId;
  final bool isYourTaskList;
  final List<AddOnModel>? currentAddons;
  final Map<int, dynamic>? currentAddonSelections;

  List<AddOnModel> _tempSelectedAddons = [];
  
  // Map to store addon-specific data (count, selected options, etc.)
  Map<int, dynamic> _addonSelections = {};

  ServiceAddonHandler({
    required this.ref,
    this.serviceId,
    this.optionId,
    this.isYourTaskList = false,
    this.currentAddons,
    this.currentAddonSelections,
  }) {
    _initializeAddons();
  }

  // Getters
  List<AddOnModel> get tempSelectedAddons => List.unmodifiable(_tempSelectedAddons);
  Map<int, dynamic> get addonSelections => Map.unmodifiable(_addonSelections);

  /// Initialize addons with current selections if editing existing task
  void _initializeAddons() {
    if (isYourTaskList && currentAddons != null) {
      _tempSelectedAddons = List.from(currentAddons!);
    }

    if (isYourTaskList && currentAddonSelections != null) {
      _addonSelections = Map.from(currentAddonSelections!);
    }
  }

  /// Handle free addons - automatically add free addons to selection
  Future<void> handleFreeAddons() async {
    if (serviceId == null) return;

    try {
      final addOns = await ref.read(addOnsProvider(serviceId!).future);
      
      for (final addon in addOns) {
        if (addon.preBookingFinalPrice?.toInt() == 0) {
          // Only add to temporary list if not already present
          if (!_tempSelectedAddons.any((a) => a.id == addon.id)) {
            _tempSelectedAddons.add(addon);
          }
        }
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error handling free addons: $e');
    }
  }

  /// Check if an addon is selected based on its type
  bool isAddonSelected(AddOnModel addon) {
    switch (addon.addonType) {
      case AddonType.direct:
        return _tempSelectedAddons.any((a) => a.id == addon.id);
      case AddonType.typeBased:
        final selection = _addonSelections[addon.id];
        return selection != null && selection['selectedOptionId'] != null;
      case AddonType.optionBased:
        // Auto-selected based on question option
        return true;
      case AddonType.countBased:
        final selection = _addonSelections[addon.id];
        return selection != null && selection['count'] > 0;
      case AddonType.multipleServices:
        final selection = _addonSelections[addon.id];
        return selection != null &&
            selection['selectedServiceIds'] != null &&
            (selection['selectedServiceIds'] as List).isNotEmpty;
      default:
        return _tempSelectedAddons.any((a) => a.id == addon.id);
    }
  }

  /// Handle addon selection based on type
  void handleAddonSelection(AddOnModel addon, {dynamic data}) {
    final addonType = addon.addonType;
    
    if (addonType == null) {
      _handleDirectAddon(addon);
      return;
    }

    switch (addonType) {
      case AddonType.direct:
        _handleDirectAddon(addon);
        break;
      case AddonType.typeBased:
        _handleTypeBasedAddon(addon, data);
        break;
      case AddonType.optionBased:
        // Auto-selected, no action needed
        break;
      case AddonType.countBased:
        _handleCountBasedAddon(addon, data);
        break;
      case AddonType.multipleServices:
        _handleMultipleServicesAddon(addon, data);
        break;
    }
    
    notifyListeners();
  }

  /// Handle direct addon selection (simple toggle)
  void _handleDirectAddon(AddOnModel addon) {
    if (_tempSelectedAddons.any((a) => a.id == addon.id)) {
      _tempSelectedAddons.removeWhere((a) => a.id == addon.id);
    } else {
      _tempSelectedAddons.add(addon);
    }
  }

  /// Handle type-based addon selection (radio button selection)
  void _handleTypeBasedAddon(AddOnModel addon, dynamic data) {
    if (data != null && data['selectedOptionId'] != null) {
      _addonSelections[addon.id!] = data;
      // Add to selected addons if not already there
      if (!_tempSelectedAddons.any((a) => a.id == addon.id)) {
        _tempSelectedAddons.add(addon);
      }
    }
  }

  /// Handle count-based addon selection (increment/decrement)
  void _handleCountBasedAddon(AddOnModel addon, dynamic data) {
    if (data != null && data['count'] != null) {
      _addonSelections[addon.id!] = data;
      if (data['count'] > 0) {
        if (!_tempSelectedAddons.any((a) => a.id == addon.id)) {
          _tempSelectedAddons.add(addon);
        }
      } else {
        _tempSelectedAddons.removeWhere((a) => a.id == addon.id);
      }
    }
  }

  /// Handle multiple services addon selection (checkbox selection)
  void _handleMultipleServicesAddon(AddOnModel addon, dynamic data) {
    if (data != null && data['selectedServiceIds'] != null) {
      _addonSelections[addon.id!] = data;
      if ((data['selectedServiceIds'] as List).isNotEmpty) {
        if (!_tempSelectedAddons.any((a) => a.id == addon.id)) {
          _tempSelectedAddons.add(addon);
        }
      } else {
        _tempSelectedAddons.removeWhere((a) => a.id == addon.id);
      }
    }
  }

  /// Get button styling based on membership type
  Map<String, dynamic> getButtonStylingByMembershipType(MembershipType? membershipType) {
    Color? buttonColor;
    Gradient? buttonGradient;
    Color textColor;

    if (membershipType == MembershipType.general) {
      buttonColor = AppColors.primary;
      textColor = Colors.white;
    } else if (membershipType == MembershipType.enterprise) {
      buttonColor = const Color(0xFF6A6A6A);
      textColor = Colors.white;
    } else if (membershipType == MembershipType.clubMembers) {
      buttonGradient = const LinearGradient(
        colors: [
          Color(0xffFFEA75),
          Color(0xffBD7611),
        ],
      );
      textColor = AppColors.primary;
    } else {
      // Default case
      buttonColor = AppColors.primary;
      textColor = Colors.white;
    }

    return {
      'buttonColor': buttonColor,
      'buttonGradient': buttonGradient,
      'textColor': textColor,
    };
  }

  /// Transform selected addons into the format required by API
  List<Map<String, dynamic>> transformSelectedAddons() {
    List<Map<String, dynamic>> transformedAddons = [];

    for (final addon in _tempSelectedAddons) {
      final addonType = addon.addonType;
      final selection = _addonSelections[addon.id];

      Map<String, dynamic> addonData = {
        "id": addon.id,
      };

      bool shouldSkipDefaultAdd = false;

      switch (addonType) {
        case AddonType.direct:
          // For direct pricing, just send the addon id
          break;

        case AddonType.typeBased:
          // For type-based, send the selected option_id
          if (selection != null && selection['selectedOptionId'] != null) {
            final selectedOptionName = selection['selectedOptionId'];
            final pricingDetail = addon.pricingDetails?.firstWhere(
              (detail) => detail.optionName == selectedOptionName,
              orElse: () => PricingDetail(),
            );
            if (pricingDetail?.optionId != null) {
              addonData["selected_type_id"] = pricingDetail!.optionId;
            }
          }
          break;

        case AddonType.optionBased:
          // For option-based, send the question_option_id
          if (addon.pricingDetails != null && addon.pricingDetails!.isNotEmpty) {
            final pricingDetail = addon.pricingDetails!.firstWhere(
              (detail) => detail.questionOptionId != null && detail.questionOptionId == optionId,
              orElse: () => PricingDetail(),
            );
            if (pricingDetail.questionOptionId != null) {
              addonData["selected_type_id"] = pricingDetail.questionOptionId;
            }
          }
          break;

        case AddonType.countBased:
          // For count-based, send the count
          if (selection != null && selection['count'] != null) {
            addonData["count"] = selection['count'];
          }
          break;

        case AddonType.multipleServices:
          // For multiple services, create separate entries for each selected service
          if (selection != null && selection['selectedServiceIds'] != null) {
            final selectedServiceIds = selection['selectedServiceIds'] as List<int>;
            if (selectedServiceIds.isNotEmpty) {
              for (final serviceId in selectedServiceIds) {
                final multipleServiceData = {
                  "id": addon.id,
                  "selected_type_id": serviceId,
                };
                transformedAddons.add(multipleServiceData);
              }
              shouldSkipDefaultAdd = true;
            }
          }
          break;

        default:
          // For unknown types, just send the addon id
          break;
      }

      if (!shouldSkipDefaultAdd) {
        transformedAddons.add(addonData);
      }
    }

    return transformedAddons;
  }

  /// Get addon selection result for YourTaskList mode
  Map<String, dynamic> getSelectionResult() {
    return {
      'addons': _tempSelectedAddons,
      'addonSelections': _addonSelections,
    };
  }

  /// Clear all selections
  void clearSelections() {
    _tempSelectedAddons.clear();
    _addonSelections.clear();
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
