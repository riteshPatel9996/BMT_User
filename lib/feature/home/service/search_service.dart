import 'package:auto_route/auto_route.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import 'package:bookmytask/feature/home/providers/search_provider.dart';
import 'package:bookmytask/feature/home/providers/selected_category_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider for SearchService
final searchServiceProvider = Provider.autoDispose<SearchService>((ref) {
  final service = SearchService(ref: ref);
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

/// Service class for handling search functionality
class SearchService {
  final Ref ref;

  SearchService({required this.ref});

  /// Handle search result tap and navigation
  /// This is the main function that handles all search result interactions
  Future<void> handleSearchResultTap({
    required String type,
    required int id,
    required String name,
    required Map<String, dynamic>? object,
    required BuildContext context,
    required VoidCallback onSearchComplete,
  }) async {
    debugPrint('SearchService: Handling search result tap - type=$type, id=$id, name=$name');
    
    // Call the completion callback to close search UI
    onSearchComplete();

    try {
      switch (type.toLowerCase()) {
        case 'category':
          await _navigateToCategory(id: id, name: name, context: context);
          break;
        case 'service':
          await _navigateToService(id: id, name: name, object: object, context: context);
          break;
        case 'package':
          await _navigateToPackage(id: id, name: name, object: object, context: context);
          break;
        default:
          debugPrint('SearchService: Unknown search result type: $type');
      }
    } catch (e) {
      debugPrint('SearchService: Error handling search result tap: $e');
      _showErrorSnackBar(context, 'Error navigating to search result');
    }
  }

  /// Navigate to category page
  Future<void> _navigateToCategory({
    required int id,
    required String name,
    required BuildContext context,
  }) async {
    debugPrint('SearchService: Navigating to category - $name (ID: $id)');
    
    // Set selected category
    ref.read(selectedCategoryProvider.notifier).state = id;
    
    // Clear any selected search result for category navigation
    ref.read(selectedSearchResultProvider.notifier).state = null;
    
    // Navigate based on platform
    if (kIsWeb) {
      context.router.push(ServiceWebRoute(
        categoryName: name,
        categoryId: id, isComeFromDiscountedServices: false,
      ));
    } else {
      context.router.push(TaskCategoriesRoute(
        categoryName: name,
        categoryId: id,
      ));
    }
  }

  /// Navigate to service page
  Future<void> _navigateToService({
    required int id,
    required String name,
    required Map<String, dynamic>? object,
    required BuildContext context,
  }) async {
    debugPrint('SearchService: Navigating to service - $name (ID: $id)');
    
    // Get category ID from service object
    final categoryId = _getCategoryIdFromObject(object);
    
    // Set selected category
    ref.read(selectedCategoryProvider.notifier).state = categoryId;
    
    // Store the selected service information for filtering
    ref.read(selectedSearchResultProvider.notifier).state = {
      'type': 'service',
      'id': id,
      'name': name,
      'object': object,
    };
    
    // Navigate based on platform
    if (kIsWeb) {
      context.router.push(ServiceWebRoute(
        categoryName: name,
        categoryId: categoryId, isComeFromDiscountedServices: false,
      ));
    } else {
      context.router.push(TaskCategoriesRoute(
        categoryName: name,
        categoryId: categoryId,
      ));
    }
  }

  /// Navigate to package page
  Future<void> _navigateToPackage({
    required int id,
    required String name,
    required Map<String, dynamic>? object,
    required BuildContext context,
  }) async {
    debugPrint('SearchService: Navigating to package - $name (ID: $id)');
    
    // Get category ID from package object
    final categoryId = _getCategoryIdFromObject(object);
    
    // Set selected category
    ref.read(selectedCategoryProvider.notifier).state = categoryId;
    
    // Store the selected package information for filtering
    ref.read(selectedSearchResultProvider.notifier).state = {
      'type': 'package',
      'id': id,
      'name': name,
      'object': object,
    };
    
    // Navigate based on platform
    if (kIsWeb) {
      context.router.push(ServiceWebRoute(
        categoryName: name,
        categoryId: categoryId, isComeFromDiscountedServices: false,
      ));
    } else {
      context.router.push(TaskCategoriesRoute(
        categoryName: name,
        categoryId: categoryId,
      ));
    }
  }

  /// Extract category ID from search result object
  int _getCategoryIdFromObject(Map<String, dynamic>? object) {
    if (object != null && object['categories'] != null) {
      final categories = object['categories'] as List;
      if (categories.isNotEmpty) {
        return categories[0]['id'] as int;
      }
    }
    return 1; // Default category ID
  }

  /// Clear search state when navigating from non-search sources
  /// This ensures that category pages show full lists instead of filtered results
  void clearSearchState() {
    debugPrint('SearchService: Clearing search state');
    ref.read(selectedSearchResultProvider.notifier).state = null;
  }

  /// Validate search result data
  bool isValidSearchResult(Map<String, dynamic> result) {
    final type = result['type'] as String?;
    final id = result['id'] as int?;
    final name = result['name'] as String?;
    
    return type != null && id != null && name != null && name.isNotEmpty;
  }

  /// Get search result display name
  String getSearchResultDisplayName(Map<String, dynamic> result) {
    return result['name'] as String? ?? 'Unknown';
  }

  /// Get search result type
  String getSearchResultType(Map<String, dynamic> result) {
    return result['type'] as String? ?? 'unknown';
  }

  /// Get search result ID
  int? getSearchResultId(Map<String, dynamic> result) {
    return result['id'] as int?;
  }

  /// Get search result object
  Map<String, dynamic>? getSearchResultObject(Map<String, dynamic> result) {
    return result['object'] as Map<String, dynamic>?;
  }

  /// Show error snackbar
  void _showErrorSnackBar(BuildContext context, String message) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  /// Dispose resources
  void dispose() {
    debugPrint('SearchService: Disposing service');
    // Clear search state when service is disposed
    clearSearchState();
  }
} 