import 'package:bookmytask/feature/task/models/service_model.dart';
import 'package:bookmytask/feature/task/screens/your_task_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_theme.dart';
import '../../../core/utility/design_utility.dart';
import '../providers/fetch_addons_provider.dart';
import '../providers/booking_notifier.dart';
import '../models/addons_model.dart';
import '../providers/fetch_price_breakdown.dart';

class AddTaskModelSheet extends StatelessWidget {
  AddTaskModelSheet({this.service, this.isYourTaskList = false, super.key});
  bool isYourTaskList;
  final ServiceModel? service;

  static Future<void> showConditionally({
    required BuildContext context,
    required WidgetRef ref,
    required ServiceModel? service,
    bool isYourTaskList = false,
  }) async {
    if (isYourTaskList) {
      if (context.mounted) {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return AddTaskModelSheet(
              service: service,
              isYourTaskList: isYourTaskList,
            );
          },
        );
      }
      return;
    }

    // Check if we should skip the modal for new tasks
    final shouldSkip = await _shouldSkipModal(ref, service);
    
    if (shouldSkip) {
      ref.read(bookingProvider.notifier).reset();
      await _updatePriceBreakdownDirectly(ref, service, []);
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => YourTaskList(service: service),
          ),
        );
      }
    } else {
      if (context.mounted) {
        ref.read(bookingProvider.notifier).reset();
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) {
            return AddTaskModelSheet(
              service: service,
              isYourTaskList: isYourTaskList,
            );
          },
        );
      }
    }
  }

  static Future<bool> _shouldSkipModal(WidgetRef ref, ServiceModel? service) async {
    try {
      final discountValue = service?.discountValue ?? 0;
      if (discountValue == 100) {
        return true;
      }
      final addOns = await ref.read(addOnsProvider(service?.id ?? 0).future);
      if (addOns.isEmpty) {
        return true;
      }

      return false;
    } catch (e) {
      print('Error checking modal conditions: $e');
      return true;
    }
  }
  static Future<void> _updatePriceBreakdownDirectly(
    WidgetRef ref,
    ServiceModel? service,
    List<String> addonIds,
  ) async {
    final serviceId = service?.id.toString() ?? '';
    
    print("=== _updatePriceBreakdownDirectly DEBUG ===");
    print("Service ID: $serviceId");
    print("Received Addon IDs: $addonIds");
    print("Addon IDs Type: ${addonIds.runtimeType}");
    print("Addon IDs Length: ${addonIds.length}");
    
    for (int i = 0; i < addonIds.length; i++) {
      print("  Addon ID [$i]: '${addonIds[i]}' (Type: ${addonIds[i].runtimeType})");
    }
    
    try {
      final breakdown = await ref.read(breakdownPriceProvider(
        (serviceId, addonIds, "", "SERVICE")
      ).future);
      
      print("Direct price breakdown success: Total=${breakdown.toPay}");
      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
    } catch (e) {
      print('Error updating price breakdown directly: $e');
      print('Error type: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snap: true,
        snapSizes: const [0.5, 0.94],
        builder: (context, scrollController) {
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -28,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 12),
                    width: 48,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              AddTaskDetails(
                isYourTaskList: isYourTaskList,
                service: service,
                scrollController: scrollController,
              ),
            ],
          );
        },
      ),
    );
  }
}

class AddTaskDetails extends ConsumerStatefulWidget {
  AddTaskDetails({this.service,
    required this.scrollController,
    this.isYourTaskList = false, super.key});
  bool isYourTaskList;
  final ServiceModel? service;
  final ScrollController scrollController;


  @override
  ConsumerState<AddTaskDetails> createState() => _AddTaskDetailsState();
}

class _AddTaskDetailsState extends ConsumerState<AddTaskDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  // Temporary list to hold selected addons until "Add task" or "Confirm" is clicked
  List<AddOnModel> tempSelectedAddons = [];

  @override
  void initState() {
    super.initState();
    
    // Immediately load current selections from bookingProvider
    final bookingData = ref.read(bookingProvider);
    tempSelectedAddons = List.from(bookingData.addons);
    
    // Handle free addons after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleFreeAddons();
    });
  }

  Future<void> _handleFreeAddons() async {
    final addOns = await ref.read(addOnsProvider(widget.service?.id ?? 0).future);
    
    for (final addon in addOns) {
      if (addon.preBookingFinalPrice?.toInt() == 0) {
        // Only add to temporary list
        if (!tempSelectedAddons.any((a) => a.id == addon.id)) {
          setState(() {
            tempSelectedAddons.add(addon);
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final addOnsAsync = ref.watch(addOnsProvider(widget.service?.id ?? 0));
    final bookingData = ref.watch(bookingProvider);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.all(16.0),
              children: [
                addOnsAsync.when(
                  data: (addOns) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.service?.name ?? "Electrical Service",
                            style: appTextTheme.titleMedium),
                        verticalSpaceMedium,
                        Container(
                          padding: const EdgeInsets.all(24),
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
                                    style: appTextTheme.titleMedium),
                              verticalSpaceSmall,
                              ...addOns.map((addon) {
                                final isSelected = tempSelectedAddons
                                    .any((selectedAddon) => selectedAddon.id == addon.id);
                                    
                                final membershipType = addon.membershipType;
                                Color? buttonColor;
                                Gradient? buttonGradient;

                                if (membershipType == MembershipType.general) {
                                  buttonColor = AppColors.primary;
                                } else if (membershipType ==
                                    MembershipType.enterprise) {
                                  buttonColor = AppColors.secondary;
                                } else if (membershipType ==
                                    MembershipType.clubMembers) {
                                  buttonGradient = const LinearGradient(
                                    colors: [
                                      Color(0xffFFEA75),
                                      Color(0xffBD7611),
                                    ],
                                  );
                                }else{
                                  buttonColor =  AppColors.primary;
                                }

                                return Column(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          color: Colors.white,
                                          border: Border.all(
                                              width: 1,
                                              color: const Color(0xffCACACA))),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 16.0, horizontal: 16),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    Text(
                                                      addon.name ??
                                                          "Spares Procurement",
                                                      style: appTextTheme
                                                          .titleSmall,
                                                    ),
                                                    horizontalSpaceTiny,
                                                    const Icon(
                                                      Icons.info_outline,
                                                      color:
                                                          AppColors.secondary,
                                                      size: 16,
                                                    )
                                                  ],
                                                ),
                                                verticalSpaceRegular,
                                                Row(
                                                  children: [
                                                    Text(
                                                      "₹${addon.price?.toInt() ?? 0}",
                                                      style: appTextTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                        decoration:
                                                            TextDecoration
                                                                .lineThrough,
                                                        color:
                                                            AppColors.secondary,
                                                      ),
                                                    ),
                                                    horizontalSpaceSmall,
                                                    Text(
                                                      "₹${addon.preBookingFinalPrice?.toInt() ?? 0}",
                                                      style: appTextTheme
                                                          .headlineSmall
                                                          ?.copyWith(
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                            InkWell(
                                                onTap: addon.preBookingFinalPrice?.toInt() == 0 
                                                    ? null  // Free add-ons can't be toggled (they're always selected)
                                                    : () {
                                                        setState(() {
                                                          if (isSelected) {
                                                            tempSelectedAddons.removeWhere((a) => a.id == addon.id);
                                                          } else {
                                                            tempSelectedAddons.add(addon);
                                                          }
                                                        });
                                                    },
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal:
                                                          isSelected || addon.preBookingFinalPrice?.toInt() == 0 ? 10 : 16,
                                                      vertical: 16),
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(10),
                                                    color: buttonColor,
                                                    gradient: buttonGradient,
                                                  ),
                                                  child: Text(
                                                    addon.preBookingFinalPrice?.toInt() == 0
                                                        ? "Free for you!"
                                                        : isSelected
                                                            ? "Selected"
                                                            : "Add to list",
                                                    style: appTextTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                            color:membershipType == MembershipType.general && isSelected || addon.preBookingFinalPrice?.toInt() == 0
                                                                ? AppColors.primary
                                                                : Colors.white ,
                                                    ),
                                                  ),
                                                )),
                                          ],
                                        ),
                                      ),
                                    ),
                                    verticalSpaceSmall,
                                  ],
                                );
                              }),
                            ],
                          ),
                        ),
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
              ],
            ),
          ),
          // Bottom Add Task Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  return ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : widget.isYourTaskList == true
                            ? () async {
                                _isLoadingNotifier.value = true;
                                
                                try {
                                  // Commit all selected addons when Confirm is clicked
                                  await _commitAddons();
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context);
                                } catch (e) {
                                  print('Error confirming addons: $e');
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context);
                                }
                              }
                            : () async {
                                _isLoadingNotifier.value = true;
                                
                                try {
                                  // Commit all selected addons when Add task is clicked
                                  await _commitAddons();
                                  // Close the modal sheet first
                                  Navigator.pop(context);

                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) {
                                            _isLoadingNotifier.value = false;
                                            return YourTaskList(
                                              service: widget.service,
                                            );
                                          }));
                                } catch (e) {
                                  print('Error adding task: $e');
                                  _isLoadingNotifier.value = false;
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
                            widget.isYourTaskList == true ? "Confirm" : "Add task",
                            style: appTextTheme.bodyMedium?.copyWith(color: Colors.white),
                          ),
                  );
                }
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _commitAddons() async {
    ref.read(bookingProvider.notifier).reset();
    for (final addon in tempSelectedAddons) {
      ref.read(bookingProvider.notifier).toggleAddon(addon);
    }
    await _updateFinalPriceBreakdown();
  }
  Future<void> _updateFinalPriceBreakdown() async {
    final serviceId = widget.service?.id.toString() ?? '';
    final addonIds = tempSelectedAddons.map((a) => a.id.toString()).toList();
    
    print("=== _updateFinalPriceBreakdown DEBUG ===");
    print("Service ID: $serviceId");
    print("Temp Selected Addons Count: ${tempSelectedAddons.length}");
    
    for (int i = 0; i < tempSelectedAddons.length; i++) {
      final addon = tempSelectedAddons[i];
      print("Addon [$i]: ID=${addon.id}, Name='${addon.name}', Price=${addon.price}, FinalPrice=${addon.finalPrice}");
    }
    
    print("Constructed Addon IDs: $addonIds");
    print("Addon IDs Type: ${addonIds.runtimeType}");
    print("Is addonIds empty: ${addonIds.isEmpty}");
    
    try {
      final breakdown = await ref.read(breakdownPriceProvider(
        (serviceId, addonIds.isEmpty ? [] : addonIds, "","SERVICE")
      ).future);
      
      print("Price breakdown success: Total=${breakdown.toPay}");
      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
    } catch (e) {
      print('Error updating price breakdown: $e');
      print('Error type: ${e.runtimeType}');
      print('Stack trace: ${StackTrace.current}');
    }
  }
}

//           showModalBottomSheet(
//                           context: context,
//                           isScrollControlled: true,
//                           backgroundColor: Colors.transparent,
//                           builder: (context) => AddNoteModelSheet(),
//                         );
