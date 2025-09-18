import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../task/models/service_model.dart';
import '../../../../task/models/cart_item.dart';
import '../../../../task/providers/cart_provider.dart';
import '../../../widgets/category_conflict_dialog.dart';
import '../../../../task/service/task_service.dart';
import '../../model/addon_model.dart';
import '../../provider/addon_provider.dart';
import '../../service/service_addon_handler.dart';
import '../common/addon_widgets.dart';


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
    );
    return result ?? false;
  }

  /// Handle button action for both confirm and add task modes
  Future<void> _handleButtonAction() async {
    _isLoadingNotifier.value = true;
    
    try {
      if (widget.isYourTaskList) {
        // For YourTaskList mode, return both addons and selections
        _isLoadingNotifier.value = false;
        final result = _addonHandler.getSelectionResult();
        Navigator.pop(context, result);
      } else {
        if (widget.isPackageServiceBooking) {
          // For package service booking, don't add to cart count but navigate to cart
          // The cart will handle the package service booking flow
          ref.read(taskServiceProvider).navigateToCart(context);
        } else {
          // Create cart item
          final cartItem = CartItem(
            service: widget.service!,
            questionOptionId: widget.optionId,
            addons: _addonHandler.tempSelectedAddons,
            addonSelections: _addonHandler.addonSelections,
            packageId: widget.packageId,
            packageBookingId: widget.packageBookingId,
            isPackageServiceBooking: widget.isPackageServiceBooking,
            categoryId: widget.categoryId,
          );

          // Check for category conflict
          final cartNotifier = ref.read(cartProvider.notifier);

          if (cartNotifier.hasDifferentCategory(widget.categoryId)) {
            // Show dialog for category conflict
            final shouldReplace = await _showCategoryConflictDialog();

            if (!shouldReplace) {
              // User cancelled, don't add to cart
              _isLoadingNotifier.value = false;
              return;
            }

            // User chose to replace, clear cart and add new item
            cartNotifier.replaceCartWithItem(cartItem);
          } else {
            // No conflict, add to cart normally
            cartNotifier.addToCart(cartItem);
          }
        }

        // Show success message and close modal
        _isLoadingNotifier.value = false;

        if (!mounted) return;
        // Close the modal
        Navigator.pop(context);

        // Automatically navigate to cart
        ref.read(taskServiceProvider).navigateToCart(context);
      }
    } catch (e) {
      debugPrint('Error handling button action: $e');
      _isLoadingNotifier.value = false;
      
      if (widget.isYourTaskList) {
        final result = _addonHandler.getSelectionResult();
        Navigator.pop(context, result);
      }
    }
  }
}
