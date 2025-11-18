import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:responsive_framework/responsive_framework.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/app_utiles.dart';
import '../../../core/utility/design_utility.dart';
import '../addons/provider/addon_provider.dart';
import '../model/cart_model.dart';
import '../providers/cart_notifier.dart';
import 'delete_confirmation_dialog.dart';

class TaskCartDetails extends ConsumerStatefulWidget {
  const TaskCartDetails({
    required this.serviceItems,
    this.addonsDetails,
    this.packageData,
    this.packageBookingData,
    super.key,
  });

  final List<ServiceItemDetail> serviceItems;
  final List<AddonDetailInfo>? addonsDetails;
  final PackageData? packageData;
  final PackageBookingData? packageBookingData;

  @override
  ConsumerState<TaskCartDetails> createState() => _TaskCartDetailsState();
}

class _TaskCartDetailsState extends ConsumerState<TaskCartDetails> {
  final ValueNotifier<int?> loadingServiceId = ValueNotifier<int?>(null);
  final ValueNotifier<int?> loadingAddonServiceId = ValueNotifier<int?>(null);

  @override
  void dispose() {
    loadingServiceId.dispose();
    loadingAddonServiceId.dispose();
    super.dispose();
  }

  // Filter addon details for a specific service
  List<AddonDetailInfo> _getServiceAddonDetails(int serviceId) {
    return widget.addonsDetails
            ?.where((addon) => addon.serviceId == serviceId)
            .toList() ??
        [];
  }

  // Show confirmation dialog before deleting service
  Future<void> _showDeleteConfirmationDialog(ServiceItemDetail item) async {
    await DeleteConfirmationDialog.show(
      context,
          serviceId: item.serviceId,
      serviceName: item.service.name,
    );
  }

  // Show confirmation dialog before deleting package
  Future<void> _showPackageDeleteConfirmationDialog() async {
    await DeleteConfirmationDialog.showPackageDelete(
      context,
      packageName: widget.packageData?.name ?? 'Package',
    );
  }


  @override
  Widget build(BuildContext context) {
    final isTablet = ResponsiveBreakpoints.of(context).smallerThan(DESKTOP);
    final isMobile = ResponsiveBreakpoints.of(context).smallerThan(TABLET);

    if (widget.serviceItems.isEmpty && widget.packageData == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...widget.serviceItems.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final serviceAddonDetails = _getServiceAddonDetails(item.serviceId);
        final addonsAsync = ref.watch(addOnsProvider(item.serviceId));
          final hasSelectedAddons = serviceAddonDetails.isNotEmpty;
          final isThisServiceLoading = loadingServiceId.value == item.serviceId;

          // Packages should not show addons, only package service bookings can have addons
          final isPackage =
              item.service.name.toLowerCase().contains('package') &&
                  !item.service.name.toLowerCase().contains('service');

          return Column(
            children: [
              Padding(
          padding: EdgeInsets.only(bottom: isMobile ? 16 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SvgPicture.string(
                    item.service.categories.icon,
                    height: 16,
                    width: 16,
                    colorFilter: const ColorFilter.mode(
                            // Color(0xffD9D9D9),
                            Color(0xffCACACA),
                      BlendMode.srcIn,
                    ),
                    placeholderBuilder: (context) => const Icon(
                      Icons.category,
                      size: 16,
                      color: AppColors.orangeColor,
                    ),
                  ),
                  horizontalSpaceSmall,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          maxLines: 3,
                          overflow: TextOverflow.visible,
                          item.service.categories.name,
                          style: appTextTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontSize: 18,
                          ),
                        ),
                        verticalSpaceTiny,
                        Row(
                          children: [
                            Text(
                              item.service.name.length > 16 
                                  ? '${item.service.name.substring(0, 16)}...'
                                  : item.service.name,
                              style: appTextTheme.headlineSmall?.copyWith(
                                fontSize: isMobile ? 14 : 16,
                                color: const Color(0xFF6A6A6A),
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '  |  ',
                              style: appTextTheme.headlineSmall?.copyWith(
                                fontSize: isMobile ? 14 : 16,
                                color: const Color(0xFF6A6A6A),
                              ),
                            ),
                            Text(
                              '${item.service.avgDuration} hour',
                              style: appTextTheme.headlineSmall?.copyWith(
                                fontSize: isMobile ? 14 : 16,
                                color: const Color(0xFF6A6A6A),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [

                      Text(
                        item.pricing != null
                            ? '₹${AppUtils.formatPrice(item.pricing!.finalPrice)}'
                            : 'Price not available',
                        style: appTextTheme.headlineSmall?.copyWith(
                          color: AppColors.secondary,
                          fontSize: 18,
                        ),
                      ),
                      horizontalSpaceSmall,
                      InkWell(
                              onTap: isThisServiceLoading
                                  ? null
                                  : () => _showDeleteConfirmationDialog(item),
                              child: isThisServiceLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        valueColor:
                                            AlwaysStoppedAnimation<Color>(
                                                AppColors.primary),
                                      ),
                                    )
                                  : const Icon(
                          Icons.delete_outline,
                          color: AppColors.secondary,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
                    // Only show addons for non-package services
                    if (!isPackage)
              addonsAsync.when(
                data: (availableAddons) {
                  final hasAddonsAvailable = availableAddons.isNotEmpty;
                  if (hasAddonsAvailable || hasSelectedAddons) {
                    return Column(
                      children: [
                                isMobile
                                    ? verticalSpaceTiny
                                    : verticalSpaceSmall,
                        Row(
                          children: [
                            const Icon(
                                      size: 16,
                              Icons.electrical_services_rounded,
                              color: Colors.transparent,
                            ),
                            horizontalSpaceSmall,
                            Expanded(
                              child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                children: [
                                  // Show selected addons if any
                                  if (hasSelectedAddons) ...[
                                            ..._getServiceAddonDetails(
                                                    item.serviceId)
                                                .map((addonDetail) => Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            bottom: 4),
                                                    child: Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      children: [
                                    Text(
                                                          addonDetail.name,
                                                          style: appTextTheme
                                                              .headlineSmall
                                            ?.copyWith(
                                                                  color: AppColors
                                                                      .secondary),
                                        ),
                                                        Text(
                                                            '₹${addonDetail.pricing!.finalPrice.toInt()}',
                                                          style: appTextTheme
                                                              .headlineSmall
                                                              ?.copyWith(
                                                              color: AppColors
                                                                  .secondary),
                                                        ),
                                                      ],
                                                    )))
                                        .toList(),
                                  ],
                                  if (hasAddonsAvailable)
                                    ValueListenableBuilder<int?>(
                                      valueListenable: loadingAddonServiceId,
                                      builder: (context, loadingServiceId, child) {
                                        final isThisServiceAddonLoading = loadingServiceId == item.serviceId;
                                        return InkWell(
                                          onTap: isThisServiceAddonLoading
                                              ? null
                                              : () async {
                                                  loadingAddonServiceId.value = item.serviceId;
                                                  try {
                                                    await ref
                                                        .read(cartNotifierProvider.notifier)
                                                        .openAddonScreen(
                                                          item: item,
                                                          context: context,
                                                        );
                                                  } catch (e) {
                                                    if (mounted) {
                                                      ScaffoldMessenger.of(context).showSnackBar(
                                                        SnackBar(
                                                          content: Text('Failed to open addon screen: $e')
                                                        ),
                                                      );
                                                    }
                                                  } finally {
                                                    if (mounted) {
                                                      loadingAddonServiceId.value = null;
                                                    }
                                                  }
                                                },
                                          child: Row(
                                            children: [
                                              if (isThisServiceAddonLoading)
                                                const SizedBox(
                                                  width: 16,
                                                  height: 16,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      AppColors.primary,
                                                    ),
                                                  ),
                                                )
                                              else
                                                Text(
                                                  hasSelectedAddons
                                                      ? 'Edit Add-ons'
                                                      : 'Add Add-ons',
                                                  style: appTextTheme.titleSmall?.copyWith(
                                                    fontSize: isTablet ? 16 : 14,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              if (!isThisServiceAddonLoading) ...[
                                                isMobile
                                                    ? horizontalSpaceTiny
                                                    : horizontalSpaceSmall,
                                                Icon(
                                                  Icons.arrow_forward_ios,
                                                  size: isMobile ? 12 : 16,
                                                  color: AppColors.primary,
                                                ),
                                              ],
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                  return const SizedBox.shrink();
                },
                loading: () => const SizedBox.shrink(),
                error: (error, stackTrace) {
                  return Text(error.toString());
                },
              )
            ],
          ),
              ),
              // Add divider between services (except for the last one)
              if (index < widget.serviceItems.length - 1) ...[
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: Color(0xFFE0E0E0),
                ),
                verticalSpaceSmall,
              ],
            ],
        );
      }).toList(),

        // Package Data
        if (widget.packageData != null) ...[
          if (widget.serviceItems.isNotEmpty) ...[
            const Divider(
              height: 1,
              thickness: 1,
              color: Color(0xFFE0E0E0),
            ),
            verticalSpaceSmall,
          ],
          Padding(
            padding: EdgeInsets.only(bottom: isMobile ? 16 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.inventory_2_outlined,
                      size: 30,
                      color: Color(0xffD9D9D9),
                    ),
                    horizontalSpaceSmall,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            // widget.packageBookingData?.packageName ??
                                'Package',
                            style: appTextTheme.titleSmall?.copyWith(
                              color: AppColors.primary,
                              fontSize: 18,
                            ),
                          ),
                          verticalSpaceTiny,
                          Text(
                            widget.packageData!.name,
                            style: appTextTheme.headlineSmall?.copyWith(
                              fontSize: isMobile ? 14 : 16,
                              color: const Color(0xFF6A6A6A),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '₹${widget.packageData!.startingPrice}',
                          style: appTextTheme.headlineSmall?.copyWith(
                            color: AppColors.secondary,
                            fontSize: 18,
                          ),
                        ),
                        horizontalSpaceSmall,
                        InkWell(
                          onTap: () => _showPackageDeleteConfirmationDialog(),
                          child: const Icon(
                            Icons.delete_outline,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
