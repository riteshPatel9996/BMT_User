import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/cart/addons/provider/addon_provider.dart';
import 'package:bookmytask/feature/cart/addons/service/service_addon_handler.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/home/models/home_data_model.dart';
import 'package:bookmytask/feature/home/providers/service_provider.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../task/screens/task_details_screen.dart';

class FeaturedTaskDetailsMobile extends ConsumerStatefulWidget {
  final HomeSectionModel section;
  final ScrollController scrollController;
  final int serviceId;
  final String? discount;

  const FeaturedTaskDetailsMobile({
    required this.section,
    required this.scrollController,
    required this.serviceId,
    this.discount,
    super.key,
  });

  @override
  ConsumerState<FeaturedTaskDetailsMobile> createState() =>
      _FeaturedTaskDetailsMobileState();
}

class _FeaturedTaskDetailsMobileState
    extends ConsumerState<FeaturedTaskDetailsMobile> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  late ServiceAddonHandler _addonHandler;

  @override
  void initState() {
    super.initState();

    _addonHandler = ServiceAddonHandler(
      ref: ref,
      serviceId: widget.serviceId,
      optionId: null,
      isYourTaskList: false,
      currentAddons: null,
      currentAddonSelections: null,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _addonHandler.handleFreeAddons();
    });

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
    final serviceAsync =
        ref.watch(serviceOrPackageByIdProvider(widget.serviceId));
    final addOnsAsync = ref.watch(addOnsProvider(widget.serviceId));

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        children: [
          Expanded(
            child: serviceAsync.when(
              data: (service) {
                if (service == null) {
                  return const Center(child: Text('Service not available'));
                }
                // Debug logging
                debugPrint(
                    'FeaturedTaskDetailsMobile: Found ${service.type}: ${service.name} (ID: ${service.id})');

                return SingleChildScrollView(
                  controller: widget.scrollController,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildServiceHeader(service, widget.discount ?? ""),
                      verticalSpaceMedium,
                      _buildServiceDescription(service),
                      verticalSpaceMedium,

                      // Addons Section
                      addOnsAsync.when(
                        data: (addOns) {
                          if (addOns.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // "Prebook and save X%" header
                              if ((service.discountValue ?? 0) > 0)
                                Text(
                                  "Prebook and save ${service.discountValue}%",
                                  style: appTextTheme.titleLarge?.copyWith(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              verticalSpaceSmall,

                              // Addon cards
                              ...addOns.map((addon) => _buildAddonCard(addon)),
                            ],
                          );
                        },
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, stack) => Center(
                          child: Text(
                            "Error loading addons: ${error.toString()}",
                            style: const TextStyle(color: Colors.red),
                          ),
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
                  "Error loading service: ${error.toString()}",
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
                    onPressed: isLoading
                        ? null
                        : () {
                            final service = serviceAsync.value;
                            if (service != null) {
                              _handleAddTaskAction(service);
                            }
                          },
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
                            "Add task",
                            style: appTextTheme.bodyMedium?.copyWith(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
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

  Widget _buildServiceHeader(ServiceModel service, String discount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xffFFBB00), Color(0xffFF9800)]),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            discount,
            style: appTextTheme.titleSmall?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ),
        verticalSpaceSmall,
        Text(
          service.name ?? 'Service',
          style: appTextTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        verticalSpaceTiny,
        if (service.categories != null && service.categories!.isNotEmpty) ...[
          Text(
            service.categories!.join(' / '),
            style: appTextTheme.bodyMedium?.copyWith(
              color: Colors.grey.shade600,
            ),
          ),
          verticalSpaceSmall,
        ],
        // Price
        RichText(
          text: TextSpan(
            children: [
              if (service.discountValue != null &&
                  service.discountValue! > 0) ...[
                TextSpan(
                  text: '₹${service.price?.toStringAsFixed(0) ?? 0} ',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.grey,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
              TextSpan(
                text: '₹${service.finalPrice?.toStringAsFixed(0) ?? 0}',
                style: appTextTheme.titleMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (service.unitType != null && service.unitQuantity != null)
                TextSpan(
                  text:
                      ' / ${service.unitQuantity} ${service.unitQuantity == 1 ? service.unitType!.toLowerCase().replaceAll(RegExp(r's$'), '') : service.unitType!.toLowerCase()}',
                  style: appTextTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade600,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceDescription(ServiceModel service) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        service.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.image,
                          color: Colors.grey.shade400,
                        ),
                      ),
                    )
                  : Icon(
                      Icons.image,
                      color: Colors.grey.shade400,
                    ),
            ),
            horizontalSpaceSmall,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: (service.description ?? '').split('-').map((feature) {
                  if (feature.trim().isEmpty) return const SizedBox();
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '•  ',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.greyColor2,
                          fontSize: 16,
                          height: 1.2,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          feature.trim(),
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                            fontSize: 15,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        ),
        verticalSpaceSmall,
        service.type == "PACKAGE"
            ? const SizedBox.shrink()
            : Align(
                alignment: Alignment.bottomRight,
                child: InkWell(
                  splashColor: AppColors.thirdColor,
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => TaskDetailsScreen(
                        service: service,
                      ),
                    );
                  },
                  child: Text(
                    'View details',
                    style: appTextTheme.headlineSmall
                        ?.copyWith(color: AppColors.primary, fontSize: 14),
                  ),
                ),
              ),
      ],
    );
  }

  Widget _buildAddonCard(dynamic addon) {
    final isSelected = _addonHandler.isAddonSelected(addon.id);
    final originalPrice = addon.price ?? 0;
    final discountedPrice = addon.preBookingFinalPrice ?? addon.price ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // Addon info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      addon.name ?? 'Addon',
                      style: appTextTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    horizontalSpaceTiny,
                    Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
                verticalSpaceTiny,
                RichText(
                  text: TextSpan(
                    children: [
                      if (originalPrice != discountedPrice) ...[
                        TextSpan(
                          text: '₹${originalPrice.toStringAsFixed(0)} ',
                          style: appTextTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                      TextSpan(
                        text: '₹${discountedPrice.toStringAsFixed(0)}',
                        style: appTextTheme.bodyMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Action button
          GestureDetector(
            onTap: () {
              _addonHandler.handleAddonSelection(addon);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color:
                    isSelected ? AppColors.orangeColor : Colors.grey.shade600,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                isSelected ? 'Free for you!' : 'Add to list',
                style: appTextTheme.bodySmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAddTaskAction(ServiceModel service) async {
    _isLoadingNotifier.value = true;

    try {
      // Use CartNotifier for consistent state management and conflict checking
      final transformedAddons = _addonHandler.transformSelectedAddons();
      final inputAddons = transformedAddons
          .map((addonData) => InputAddon(
                id: addonData['id'] as int,
                serviceId: service.id ?? 0,
                selectedTypeId: addonData['selected_type_id'] as int?,
                count: addonData['count'] as int?,
                selectedQuestionOptionId:
                    addonData['selected_question_option_id'] as int?,
              ))
          .toList();

      // Get category ID from the action data or service categories
      int categoryId = 1; // Default category ID

      // First try to get from action.category_ids
      final actionCategoryIds =
          widget.section.items?.first.data?.action?.categoryIds;
      if (actionCategoryIds != null && actionCategoryIds.isNotEmpty) {
        categoryId = actionCategoryIds.first;
      } else if (service.categories?.isNotEmpty == true) {
        // Fallback to service categories
        categoryId = service.categories!.first as int;
      }

      await ref.read(cartNotifierProvider.notifier).addToCart(
            service: service,
            context: context,
            optionId: null,
            packageId: null,
            packageBookingId: null,
            isPackageServiceBooking: false,
            preSelectedAddons: inputAddons,
          );

      // Navigate to cart after successful addition
      ref.read(taskServiceProvider).navigateToCart(context);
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

//                Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: (widget.service.description ?? '')
//                       .split('-')
//                       .map((feature) {
//                     if (feature.trim().isEmpty) return const SizedBox();
//                     return Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           '•  ',
//                           style: appTextTheme.headlineSmall?.copyWith(
//                             color: AppColors.greyColor2,
//                             fontSize: 16.sp,
//                             height: 1.2,
//                           ),
//                         ),
//                         Expanded(
//                           child: Text(
//                             feature.trim(),
//                             style: appTextTheme.headlineSmall?.copyWith(
//                               color: AppColors.secondary,
//                               fontSize: 15.sp,
//                               height: 1.2,
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//                 ),
