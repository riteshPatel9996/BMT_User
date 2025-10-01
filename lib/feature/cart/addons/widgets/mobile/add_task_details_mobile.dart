import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../task/models/service_model.dart';
import '../../../../task/providers/cart_provider.dart';
import '../../../model/add_cart_item_model.dart';
import '../../../widgets/category_conflict_dialog.dart';
import '../../model/addon_model.dart';
import '../../provider/addon_provider.dart';
import '../../service/service_addon_handler.dart';
import '../common/addon_widgets.dart';
import '../../../providers/fetch_cart_provider.dart';
import '../../../repository/cart_repository.dart';
import '../../../providers/cart_notifier.dart';


class AddTaskDetailsMobile extends ConsumerStatefulWidget {
  final ServiceModel? service;
  final ScrollController scrollController;
  final bool isYourTaskList;
  final List<AddOnModel>? currentAddons;
  final Map<int, dynamic>? currentAddonSelections;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int? optionId;

  const AddTaskDetailsMobile({
    this.service,
    required this.scrollController,
    this.isYourTaskList = false,
    this.currentAddons,
    this.currentAddonSelections,
    required this.categoryId,
    this.packageId,
    this.packageBookingId,
    this.isPackageServiceBooking = false,
    this.optionId,
    super.key,
  });

  @override
  ConsumerState<AddTaskDetailsMobile> createState() => _AddTaskDetailsMobileState();
}

class _AddTaskDetailsMobileState extends ConsumerState<AddTaskDetailsMobile> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  late ServiceAddonHandler _addonHandler;

  // SIMPLE SERVER-SIDE CART OPERATION FOR SERVICE WITH ADDONS
  Future<bool> addServiceWithAddonsToCart(ServiceModel service, int? optionId, List<AddOnModel> addons, BuildContext context) async {
    try {
      final transformedAddons = _addonHandler.transformSelectedAddons();
      final inputAddons = transformedAddons.map((addonData) => InputAddon(
        id: addonData['id'] as int,
        serviceId: service.id ?? 0,
        selectedTypeId: addonData['selected_type_id'] as int?,
        count: addonData['count'] as int?,
        selectedQuestionOptionId: addonData['selected_question_option_id'] as int?,
      )).toList();

      final result = await ref.read(cartRepositoryProvider).addServiceToCart(
        serviceId: service.id ?? 0,
        questionOptionId: optionId,
        addons: inputAddons,
      );
      
      return result.fold(
        (failure) {
          if (failure.message?.contains("Service already exists") == true ||
              failure.message?.contains("SERVICE_ALREADY_EXISTS") == true) {
            ref.invalidate(fetchCartProvider);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Service already in cart! Taking you to your cart.'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
            
            return true; // Treat as success
          }
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to add service: ${failure.message}')),
          );
          return false;
        },
        (success) {
          ref.invalidate(fetchCartProvider);
          return true;
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding service: $e')),
      );
      return false;
    }
  }

  // SIMPLE SERVER-SIDE CART OPERATION FOR UPDATING ADDONS
  void updateAddonInCart(AddOnModel addon, BuildContext context) async {
    final inputAddon = InputAddon(
      id: addon.id!,
      serviceId: addon.serviceId ?? 0,
    );

    final result = await ref.read(cartRepositoryProvider).updateAddonInCart(
      addon: inputAddon,
    );
    
    result.fold(
      (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update addon: ${failure.message}')),
        );
      },
      (success) {
        // Invalidate cart provider to refresh UI
        ref.invalidate(fetchCartProvider);
      },
    );
  }

  @override
  void initState() {
    super.initState();
    
    // Initialize the addon handler with current state
    _addonHandler = ServiceAddonHandler(
      ref: ref,
      serviceId: widget.service?.id,
      optionId: widget.optionId,
      isYourTaskList: widget.isYourTaskList,
      currentAddons: widget.currentAddons,
      currentAddonSelections: widget.currentAddonSelections,
    );

    // Handle free addons after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addonHandler.handleFreeAddons();
    });

    // Listen to addon handler changes
    _addonHandler.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    _addonHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addOnsAsync = ref.watch(addOnsProvider(widget.service?.id ?? 0));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.service?.name ?? "Electrical Service",
              style: appTextTheme.titleMedium,
            ),
          ),
          verticalSpaceMedium,
          
          // Scrollable content section
          Expanded(
            child: addOnsAsync.when(
              data: (addOns) {
                return SingleChildScrollView(
                  controller: widget.scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F2F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if ((widget.service?.discountValue ?? 0) > 0)
                              Text(
                                "Prebook and save ${widget.service?.discountValue}%",
                                style: appTextTheme.titleMedium,
                              ),
                            verticalSpaceSmall,
                            
                            // Mobile layout - vertical list
                            ...addOns.map((addon) => AddonWidgetBuilder.buildAddonWidget(
                              addon,
                              _addonHandler,
                              isWeb: false,
                            )),
                          ],
                        ),
                      ),
                      // Add bottom padding to ensure content doesn't get cut off
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Text(
                  "Error loading addons: ${error.toString()}",
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ),
          ),

          // Bottom Add Task Button - fixed at bottom
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading ? null : _handleButtonAction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2.0,
                            ),
                          )
                        : Text(
                            widget.isYourTaskList == true ? "Confirm" : "Add task",
                            style: appTextTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontSize: kIsWeb ? 24 : 18,
                              fontWeight: kIsWeb ? FontWeight.w400 : FontWeight.w500,
                            ),
                          ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Show dialog when trying to add service from different category
  Future<bool> _showCategoryConflictDialog() async {
    final cartNotifier = ref.read(cartProvider.notifier);
    final currentCategoryName = cartNotifier.getCartCategoryName();
    final newCategoryName = cartNotifier.getCategoryNameById(widget.categoryId);

    final result = await CategoryConflictDialog.show(
      context,
      currentCategoryName: currentCategoryName ?? 'Unknown Category',
      newCategoryName: newCategoryName,
      // No conflictType needed for category conflicts from addon screen
    );
    return result ?? false;
  }

  /// Handle button action for both confirm and add task modes
  Future<void> _handleButtonAction() async {
    if (widget.isYourTaskList) {
      // For YourTaskList mode, show loading in button and process addons
      _isLoadingNotifier.value = true;
      
      try {
        final result = _addonHandler.getSelectionResult();
        
        // Process addons directly here instead of in openAddonScreen
        final selectedAddons = result['addons'] as List<AddOnModel>? ?? [];
        final addonSelections = result['addonSelections'] as Map<int, dynamic>? ?? {};
        
        await ref.read(cartNotifierProvider.notifier).manageAddonsForService(
          serviceId: widget.service!.id ?? 0,
          selectedAddons: selectedAddons,
          addonSelections: addonSelections,
          context: context,
        );
        
        // Close the screen after processing is complete
        if (mounted) {
          Navigator.pop(context);
        }
      } catch (e) {
        debugPrint('Error in YourTaskList mode: $e');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        _isLoadingNotifier.value = false;
      }
    } else {
      _isLoadingNotifier.value = true;
      
      try {
        // Use CartNotifier for consistent state management and conflict checking
        final transformedAddons = _addonHandler.transformSelectedAddons();
        final inputAddons = transformedAddons.map((addonData) => InputAddon(
          id: addonData['id'] as int,
          serviceId: widget.service!.id ?? 0,
          selectedTypeId: addonData['selected_type_id'] as int?,
          count: addonData['count'] as int?,
          selectedQuestionOptionId: addonData['selected_question_option_id'] as int?,
        )).toList();

        await ref.read(cartNotifierProvider.notifier).addToCart(
          service: widget.service!,
          context: context,
          categoryId: widget.categoryId,
          optionId: widget.optionId,
          packageId: widget.packageId,
          packageBookingId: widget.packageBookingId,
          isPackageServiceBooking: widget.isPackageServiceBooking,
          preSelectedAddons: inputAddons,
        );
      } catch (e) {
        debugPrint('Error handling button action: $e');
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e')),
          );
        }
      } finally {
        _isLoadingNotifier.value = false;
      }
    }
  }
}
