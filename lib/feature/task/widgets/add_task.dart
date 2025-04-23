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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.5,
        maxChildSize: 0.95,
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
              ),
            ],
          );
        },
      ),
    );
  }
}

class AddTaskDetails extends ConsumerStatefulWidget {
  AddTaskDetails({this.service, this.isYourTaskList = false, super.key});
  bool isYourTaskList;
  final ServiceModel? service;

  @override
  ConsumerState<AddTaskDetails> createState() => _AddTaskDetailsState();
}

class _AddTaskDetailsState extends ConsumerState<AddTaskDetails> {
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Handle free addons after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleFreeAddons();
    });
  }

  Future<void> _handleFreeAddons() async {
    final addOns = await ref.read(addOnsProvider(widget.service?.id ?? 0).future);
    final bookingData = ref.read(bookingProvider);
    
    for (final addon in addOns) {
      if (addon.preBookingFinalPrice?.toInt() == 0) {
        final isAlreadyAdded = bookingData.addons
            .any((selectedAddon) => selectedAddon.id == addon.id);
        if (!isAlreadyAdded) {
          ref.read(bookingProvider.notifier).toggleAddon(addon);
        }
      }
    }
    
    // Update price breakdown after adding free addons
    await _updatePriceBreakdown(addOns.first);
  }

  Future<void> _updatePriceBreakdown(AddOnModel addon) async {
    final bookingData = ref.read(bookingProvider);
    final serviceId = widget.service?.id.toString() ?? '';
    final addonIds = bookingData.addons.map((a) => a.id.toString()).toList();
    
    try {
      final breakdown = await ref.read(breakdownPriceProvider(
        (serviceId, addonIds.isEmpty ? [] : addonIds, "")
      ).future);
      
      print("BreakDown:::: $breakdown");
      ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
    } catch (e) {
      print('Error updating price breakdown: $e');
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
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: addOnsAsync.when(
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
                                final isSelected = bookingData.addons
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
                                                    : () async {
                                                        ref.read(bookingProvider.notifier).toggleAddon(addon);
                                                        await _updatePriceBreakdown(addon);
                                                        print(isSelected
                                                            ? "Removed addon: ${addon.name} ${addon.id}"
                                                            : "Added addon: ${addon.name} ${addon.id}");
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
                                                            color: isSelected || addon.preBookingFinalPrice?.toInt() == 0
                                                                ? AppColors.primary
                                                                : Colors.white),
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
              ),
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
                                
                                // Explicitly update price breakdown before closing
                                final bookingData = ref.read(bookingProvider);
                                final serviceId = widget.service?.id.toString() ?? '';
                                final addonIds = bookingData.addons.map((a) => a.id.toString()).toList();
                                
                                try {
                                  final breakdown = await ref.read(breakdownPriceProvider(
                                    (serviceId, addonIds.isEmpty ? [] : addonIds, "")
                                  ).future);

                                  ref.read(bookingProvider.notifier).updatePriceBreakdown(breakdown);
                                  ref.refresh(breakdownPriceProvider((serviceId, addonIds.isEmpty ? [] : addonIds, "")));
                                  
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context);
                                } catch (e) {
                                  print('Error updating price breakdown on confirm: $e');
                                  _isLoadingNotifier.value = false;
                                  Navigator.pop(context);
                                }
                              }
                            : () {
                                _isLoadingNotifier.value = true;
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) {
                                          _isLoadingNotifier.value = false;
                                          return YourTaskList(
                                            service: widget.service,
                                          );
                                        }));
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
}

//           showModalBottomSheet(
//                           context: context,
//                           isScrollControlled: true,
//                           backgroundColor: Colors.transparent,
//                           builder: (context) => AddNoteModelSheet(),
//                         );
