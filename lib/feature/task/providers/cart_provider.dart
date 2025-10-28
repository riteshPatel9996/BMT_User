import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/task/models/cart_item.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(() => CartNotifier());

class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() {
    return [];
  }

  // Helper method to determine if a cart item is a package
  bool _isPackageItem(CartItem item) {
    return item.service.type == "PACKAGE" ||
        item.packageId != null ||
        item.isPackageServiceBooking;
  }

  // Public method to check if an item is a package (for external access)
  bool isPackageItem(CartItem item) {
    return _isPackageItem(item);
  }

  // Transform cart items to the new API format
  Map<String, dynamic> toApiFormat() {
    // Check if this is a package booking
    final isPackageBooking = state
        .any((item) => item.isPackageServiceBooking || item.packageId != null);

    if (isPackageBooking) {
      // For packages, return package format
      final packageItem = state.firstWhere(
        (item) => item.isPackageServiceBooking || item.packageId != null,
        orElse: () => state.first,
      );

      final packageId = packageItem.packageId ?? packageItem.service.id ?? 0;
      final optionId = packageItem.questionOptionId;

      // Collect all addons from all cart items
      final allAddons = <Map<String, dynamic>>[];
      for (final item in state) {
        for (final addon in item.addons) {
          final addonData = <String, dynamic>{
            'id': addon.id,
          };

          // Handle different addon types
          final addonType = addon.addonType;
          if (addonType != null) {
            switch (addonType) {
              case AddonType.typeBased:
                // For type-based addons, we need to find the selected option
                if (addon.pricingDetails != null &&
                    addon.pricingDetails!.isNotEmpty) {
                  final selectedDetail = addon.pricingDetails!.first;
                  if (selectedDetail.optionId != null) {
                    addonData['selected_type_id'] = selectedDetail.optionId;
                  }
                }
                break;
              case AddonType.countBased:
                // For count-based addons, get the count from addon selections
                final selection = item.addonSelections[addon.id];
                if (selection != null && selection['count'] != null) {
                  addonData['count'] = selection['count'];
                }
                break;
              case AddonType.multipleServices:
                // For multiple services addons
                if (addon.pricingDetails != null) {
                  final selectedServices = addon.pricingDetails!
                      .where((detail) => detail.serviceId != null)
                      .map((detail) => {'service_id': detail.serviceId})
                      .toList();
                  if (selectedServices.isNotEmpty) {
                    addonData['selected_services_under_addon'] =
                        selectedServices;
                  }
                }
                break;
              default:
                break;
            }
          }

          allAddons.add(addonData);
        }
      }

      return {
        'service_id': packageId,
        'option_id': optionId,
        'package_id': packageId,
        'addons': allAddons,
        'type': 'PACKAGE'
      };
    }

    // For regular services, use the existing format
    final serviceItems = state
        .map((item) => {
              'service_id': item.service.id,
              if (item.questionOptionId != null)
                'question_option_id': item.questionOptionId,
            })
        .toList();

    // Collect all addons from all cart items, properly associated with their services
    final allAddons = <Map<String, dynamic>>[];
    for (final item in state) {
      for (final addon in item.addons) {
        final addonData = <String, dynamic>{
          'id': addon.id,
          'service_id':
              item.service.id, // Associate addon with the service it belongs to
        };

        // Handle different addon types
        final addonType = addon.addonType;
        if (addonType != null) {
          switch (addonType) {
            case AddonType.typeBased:
              // For type-based addons, we need to find the selected option
              if (addon.pricingDetails != null &&
                  addon.pricingDetails!.isNotEmpty) {
                final selectedDetail = addon.pricingDetails!.first;
                if (selectedDetail.optionId != null) {
                  addonData['selected_type_id'] = selectedDetail.optionId;
                }
              }
              break;
            case AddonType.countBased:
              // For count-based addons, get the count from addon selections
              final selection = item.addonSelections[addon.id];
              if (selection != null && selection['count'] != null) {
                addonData['count'] = selection['count'];
              }
              break;
            case AddonType.multipleServices:
              // For multiple services addons
              if (addon.pricingDetails != null) {
                final selectedServices = addon.pricingDetails!
                    .where((detail) => detail.serviceId != null)
                    .map((detail) => {'service_id': detail.serviceId})
                    .toList();
                if (selectedServices.isNotEmpty) {
                  addonData['selected_services_under_addon'] = selectedServices;
                }
              }
              break;
            default:
              break;
          }
        }

        allAddons.add(addonData);
      }
    }

    return {
      'service_items': serviceItems,
      'option_id': null,
      'package_id': null,
      'addons': allAddons,
      'type': 'SERVICE'
    };
  }
}
