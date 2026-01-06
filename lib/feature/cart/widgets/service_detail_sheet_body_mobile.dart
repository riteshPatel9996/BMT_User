import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/cart/addons/provider/addon_provider.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/cart/widgets/show_service_details.dart';
import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/provider/guest_login_provider.dart';
import '../../../core/widgets/loader.dart';
import '../../home/providers/service_detail_home_provider.dart';
import '../addons/model/addon_model.dart';
import '../addons/widgets/common/addon_list_tile.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ServiceDetailSheetBodyMobile extends ConsumerStatefulWidget {
  final int? serviceId;

  const ServiceDetailSheetBodyMobile({this.serviceId, super.key});

  @override
  ConsumerState<ServiceDetailSheetBodyMobile> createState() =>
      _ServiceDetailSheetBodyMobileState();
}

class _ServiceDetailSheetBodyMobileState
    extends ConsumerState<ServiceDetailSheetBodyMobile> {
  final Map<int, bool> selectedAddons = {};
  final ValueNotifier<int?> isLoading = ValueNotifier<int?>(null);

  @override
  void dispose() {
    isLoading.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.serviceId == null) {
      return const Center(
        child: Text('Service ID not available'),
      );
    }

    final serviceDetail =
    ref.watch(serviceDetailsHomeProvider(widget.serviceId!));
    final addonsAsync = ref.watch(addOnsProvider(widget.serviceId!));

    final isServiceLoading = serviceDetail.isLoading;
    final isAddonsLoading = addonsAsync.isLoading;
    final isDataLoading = isServiceLoading || isAddonsLoading;

    if (isDataLoading) {
      if (kIsWeb) {
        return const Center(
          child: CommonLoader(),
        );
      }
      return const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: 200,
            child: Center(
              child: CommonLoader(),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              height: 56,
            ),
          ),
        ],
      );
    }

    return serviceDetail.when(
      data: (service) {
        return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * (kIsWeb ? 0.5 : 0.75),
                  ),
                  child: SingleChildScrollView(
                    padding:kIsWeb ? EdgeInsets.zero:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ShowServiceDetail(service: service),
                        verticalSpaceMedium,
                        addonsAsync.when(
                        data: (addons) {
                          if (addons.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Column(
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
                                    if (service.discountValue != null &&
                                        service.discountValue != 0)
                                      Text(
                                        "Prebook and save ${service.discountValue}%",
                                        style:
                                        appTextTheme.titleMedium?.copyWith(
                                          fontSize: kIsWeb ? 18 : 18.sp,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    if (service.discountValue != null &&
                                        service.discountValue != 0)
                                      verticalSpaceSmall,
                                    ...addons
                                        .where((addon) => addon.id != null)
                                        .map((addon) {
                                      final addonId = addon.id!;
                                      final styling =
                                      getButtonStylingByMembershipType(
                                          addon.membershipType);
                                      return CommonAddonListTile(
                                        buttonGradient:
                                        styling['buttonGradient']
                                        as Gradient?,
                                        textColor:
                                        styling['textColor'] as Color,
                                        buttonColor:
                                        styling['buttonColor'] as Color?,
                                        addon: addon,
                                        isSelected:
                                        selectedAddons[addonId] ?? false,
                                        membershipType: addon.membershipType,
                                        onTap: () {
                                          setState(() {
                                            selectedAddons[addonId] =
                                            !(selectedAddons[addonId] ??
                                                false);
                                          });
                                        },
                                        isWeb: false,
                                      );
                                    }),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                        loading: () => const SizedBox.shrink(),
                        error: (error, stack) => const SizedBox.shrink(),
                      )
                    ],
                  ),
                ),
              ),
            ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: SizedBox(
                  width: double.infinity,
                  child: ValueListenableBuilder<int?>(
                    valueListenable: isLoading,
                    builder: (context, loadingId, child) {
                      final isCurrentlyLoading = loadingId == service.id;
                      return ElevatedButton(
                        onPressed: isCurrentlyLoading
                            ? null
                            : () {
                          if (AuthGuard.requireAuth(context, ref)) {
                            addServiceToCart(service, context);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isCurrentlyLoading
                            ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : Text(
                          'Add task',
                          style: appTextTheme.bodyMedium?.copyWith(
                            color: Colors.white,
                            fontSize: kIsWeb ? 18 : 18.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          );
      },
      loading: () => const Center(
        child: CircularProgressIndicator(),
      ),
      error: (error, stack) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text('Error loading service: $error'),
          ),
        );
      },
    );
  }
  //
  // Widget buildAddonsSection(BuildContext context, WidgetRef ref, int? serviceId,
  //     ServiceModel service) {
  //   if (serviceId == null) {
  //     return const SizedBox.shrink();
  //   }
  //
  //   final addonsAsync = ref.watch(addOnsProvider(serviceId));
  //
  //   return
  // }

  Map<String, dynamic> getButtonStylingByMembershipType(
      MembershipType? membershipType) {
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

  void addServiceToCart(ServiceModel service, BuildContext context) async {
    if (service.id == null) return;

    try {
      isLoading.value = service.id;

      final addonsAsync = ref.read(addOnsProvider(service.id!));
      final hasAddonsDisplayed = addonsAsync.maybeWhen(
        data: (addons) => addons.isNotEmpty,
        orElse: () => false,
      );

      final selectedAddonIds = selectedAddons.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      final inputAddons = selectedAddonIds.isEmpty
          ? (hasAddonsDisplayed ? <InputAddon>[] : null)
          : selectedAddonIds
          .map((addonId) => InputAddon(
        id: addonId,
        serviceId: service.id!,
      ))
          .toList();

      bool needsDynamicQuestions = (service.pricingType == "QUESTION_BASED" ||
          (service.type == "PACKAGE" &&
              service.packageSubtype == "LINKED_TO_SERVICE"));
      if (needsDynamicQuestions) {
        ref
            .read(cartNotifierProvider.notifier)
            .showDynamicQuestionnaireFromHome(
          service: service,
          context: context,
          packageId: service.type == "PACKAGE" ? service.id : null,
          addonsFromHome: inputAddons,
        );
      } else {
        await ref.read(cartNotifierProvider.notifier).addToCart(
          service: service,
          context: context,
          packageId: service.type == "PACKAGE" ? service.id : null,
          packageBookingId: null,
          isPackageServiceBooking: false,
          isFromTaskDetails: false,
          preSelectedAddons: inputAddons,
          isFromHome: true,
        );
      }
    } catch (e) {
      debugPrint('Error adding service to cart: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add service: $e')),
        );
      }
    } finally {
      if (mounted) {
        isLoading.value = null;
      }
    }
  }
}
