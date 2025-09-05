import 'dart:convert';
import 'package:bookmytask/core/provider/shared_prefs_provider.dart';
import 'package:bookmytask/feature/cart/addons/model/addon_model.dart';
import 'package:bookmytask/feature/task/models/cart_item.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/home/providers/categories_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final cartProvider =
    NotifierProvider<CartNotifier, List<CartItem>>(() => CartNotifier());

class CartNotifier extends Notifier<List<CartItem>> {
  static const String _cartKey = 'cart_items';

  @override
  List<CartItem> build() {
    return _loadCartFromPrefs();
  }

  List<CartItem> _loadCartFromPrefs() {
    try {
      final prefs = ref.read(prefsProvider);
      final cartJson = prefs.getString(_cartKey);
      if (cartJson != null) {
        final List<dynamic> cartList = json.decode(cartJson);
        final cartItems = cartList.map((item) {
          final serviceMap = item['service'] as Map<String, dynamic>;
          final service = ServiceModel.fromJson(serviceMap);
          final categoryId = item['category_id'];

          final cartItem = CartItem.fromMap(item, service);
          return cartItem;
        }).toList();

        return cartItems;
      }
    } catch (e) {
      print('Error loading cart from prefs: $e');
    }
    return [];
  }

  void _saveCartToPrefs(List<CartItem> cart) {
    try {
      final prefs = ref.read(prefsProvider);
      final cartJson = json.encode(cart
          .map((item) => {
                'service': item.service.toJson(),
                'question_option_id': item.questionOptionId,
                'addons': item.addons.map((addon) => addon.toMap()).toList(),
                'package_id': item.packageId,
                'package_booking_id': item.packageBookingId,
                'is_package_service_booking': item.isPackageServiceBooking,
                'category_id': item.categoryId,
              })
          .toList());
      prefs.setString(_cartKey, cartJson);
    } catch (e) {
      print('Error saving cart to prefs: $e');
    }
  }

  void addToCart(CartItem item) {
    final currentCart = List<CartItem>.from(state);

    // Check if the new item is a package
    final isNewItemPackage = _isPackageItem(item);

    // Check if cart already has packages or services
    if (currentCart.isNotEmpty) {
      final hasPackagesInCart =
          currentCart.any((cartItem) => _isPackageItem(cartItem));
      final hasServicesInCart =
          currentCart.any((cartItem) => !_isPackageItem(cartItem));

      // If adding a package and cart has services, remove all services
      if (isNewItemPackage && hasServicesInCart) {
        currentCart.removeWhere((cartItem) => !_isPackageItem(cartItem));
      }

      // If adding a service and cart has packages, remove all packages
      if (!isNewItemPackage && hasPackagesInCart) {
        currentCart.removeWhere((cartItem) => _isPackageItem(cartItem));
      }
    }

    // Check if item already exists (same service and question option)
    final existingIndex = currentCart.indexWhere((cartItem) =>
        cartItem.service.id == item.service.id &&
        cartItem.questionOptionId == item.questionOptionId);

    if (existingIndex >= 0) {
      // Update existing item
      currentCart[existingIndex] = item;
    } else {
      // Add new item
      currentCart.add(item);
    }

    state = currentCart;
    _saveCartToPrefs(currentCart);
  }

  void removeFromCart(CartItem item) {
    final currentCart = List<CartItem>.from(state);
    currentCart.removeWhere((cartItem) =>
        cartItem.service.id == item.service.id &&
        cartItem.questionOptionId == item.questionOptionId);

    state = currentCart;
    _saveCartToPrefs(currentCart);
  }

  void removeFromCartByServiceId(int serviceId, int? questionOptionId) {
    final currentCart = List<CartItem>.from(state);
    currentCart.removeWhere((cartItem) =>
        cartItem.service.id == serviceId &&
        cartItem.questionOptionId == questionOptionId);

    state = currentCart;
    _saveCartToPrefs(currentCart);
  }

  void clearCart() {
    state = [];
    _saveCartToPrefs([]);
  }

  void updateCartItem(CartItem item) {
    final currentCart = List<CartItem>.from(state);
    final index = currentCart.indexWhere((cartItem) =>
        cartItem.service.id == item.service.id &&
        cartItem.questionOptionId == item.questionOptionId);

    if (index >= 0) {
      currentCart[index] = item;
      state = currentCart;
      _saveCartToPrefs(currentCart);
    }
  }

  // Method to update coupon for all cart items in the same category
  void updateCouponForCategory(int categoryId, String? couponCode) {
    final currentCart = List<CartItem>.from(state);
    bool hasChanges = false;

    for (int i = 0; i < currentCart.length; i++) {
      if (currentCart[i].categoryId == categoryId) {
        currentCart[i] = currentCart[i].copyWith(couponCode: couponCode);
        hasChanges = true;
      }
    }

    if (hasChanges) {
      state = currentCart;
      _saveCartToPrefs(currentCart);
    }
  }

  bool isInCart(int serviceId, int? questionOptionId) {
    return state.any((item) =>
        item.service.id == serviceId &&
        item.questionOptionId == questionOptionId);
  }

  CartItem? getCartItem(int serviceId, int? questionOptionId) {
    try {
      return state.firstWhere((item) =>
          item.service.id == serviceId &&
          item.questionOptionId == questionOptionId);
    } catch (e) {
      return null;
    }
  }

  List<CartItem> getCartItemsByCategory(int categoryId) {
    return state.where((item) => item.categoryId == categoryId).toList();
  }

  int getCartItemCount() {
    return state.length;
  }

  // Check if cart has items from a different category
  bool hasDifferentCategory(int categoryId) {
    if (state.isEmpty) return false;

    final hasDifferent = state.any((item) => item.categoryId != categoryId);

    return hasDifferent;
  }

  // Get the category ID of items currently in cart
  int? getCartCategoryId() {
    if (state.isEmpty) return null;
    return state.first.categoryId;
  }

  // Get category name for display in dialog
  String? getCartCategoryName() {
    if (state.isEmpty) return null;

    try {
      final categories = ref.read(categoriesProvider).value;
      if (categories != null) {
        final category = categories.firstWhere(
          (cat) => cat.id == state.first.categoryId,
          orElse: () => throw Exception('Category not found'),
        );
        return category.name;
      }
    } catch (e) {
      print('Error getting category name: $e');
    }

    // Fallback to category ID if name not found
    return "Category ${state.first.categoryId}";
  }

  // Get category name by ID
  String getCategoryNameById(int categoryId) {
    try {
      final categories = ref.read(categoriesProvider).value;
      if (categories != null) {
        final category = categories.firstWhere(
          (cat) => cat.id == categoryId,
          orElse: () => throw Exception('Category not found'),
        );
        return category.name;
      }
    } catch (e) {
      print('Error getting category name by ID: $e');
    }

    // Fallback to category ID if name not found
    return "Category $categoryId";
  }

  // Replace cart with new item (clears existing cart and adds new item)
  void replaceCartWithItem(CartItem item) {
    state = [item];
    _saveCartToPrefs([item]);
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
