import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/text_theme.dart';
import '../../../../../core/utility/design_utility.dart';
import '../../../../task/models/service_model.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:bookmytask/core/router/app_router.gr.dart';
import '../../model/addon_model.dart';
import '../../provider/addon_provider.dart';
import '../../service/service_addon_handler.dart';
import '../common/addon_widgets.dart';


class AddTaskDetailsWeb extends ConsumerStatefulWidget {
  final ServiceModel? service;
  final ScrollController scrollController;
  final bool isYourTaskList;
  final List<AddOnModel>? currentAddons;
  final Map<int, dynamic>? currentAddonSelections;
  final int? packageId;
  final int? packageBookingId;
  final bool isPackageServiceBooking;
  final int? optionId;

  const AddTaskDetailsWeb({
    this.service,
    required this.scrollController,
    this.isYourTaskList = false,
    this.currentAddons,
    this.currentAddonSelections,
    this.packageId,
    this.packageBookingId,
    this.isPackageServiceBooking = false,
    this.optionId,
    super.key,
  });

  @override
  ConsumerState<AddTaskDetailsWeb> createState() => _AddTaskDetailsWebState();
}

class _AddTaskDetailsWebState extends ConsumerState<AddTaskDetailsWeb> {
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              widget.service?.name ?? "Electrical Service",
              style: appTextTheme.titleMedium,
            ),
          ),
          verticalSpaceMedium,
          
          Flexible(
            fit: FlexFit.loose,
            child: SingleChildScrollView(
              child: addOnsAsync.when(
                data: (addOns) {
                  if (addOns.isEmpty) {
                    return const Center(child: Text('No add-ons available'));
                  }
                  
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF2F2F2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if ((widget.service?.discountValue ?? 0) > 0)
                          Text(
                            "Prebook and save ${widget.service?.discountValue}%",
                            style: appTextTheme.titleMedium,
                          ),
                        verticalSpaceSmall,
                        
                        // Web layout - 2-column grid
                        _buildWebAddonGrid(addOns),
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
          ),
          
          verticalSpaceMedium,
          
          // Bottom Add Task Button
          SizedBox(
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
                      borderRadius: BorderRadius.circular(kIsWeb ? 8: 12),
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
        ],
      ),
    );
  }

  Widget _buildWebAddonGrid(List<AddOnModel> addOns) {
    return SingleChildScrollView(
      child: Column(
        children: [
          for (int i = 0; i < addOns.length; i += 2)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AddonWidgetBuilder.buildAddonWidget(
                      addOns[i],
                      _addonHandler,
                      isWeb: true,
                    ),
                  ),
                  if (i + 1 < addOns.length) ...[
                    Expanded(
                      child: AddonWidgetBuilder.buildAddonWidget(
                        addOns[i + 1],
                        _addonHandler,
                        isWeb: true,
                      ),
                    ),
                  ] else ...[
                    horizontalSpaceRegular,
                    const Expanded(child: SizedBox()),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _handleButtonAction() async {
    _isLoadingNotifier.value = true;

    try {
      if (widget.isYourTaskList) {
        // Handle editing existing addons
        final result = _addonHandler.getSelectionResult();
        await ref.read(cartNotifierProvider.notifier).manageAddonsForService(
          serviceId: widget.service?.id ?? 0,
          selectedAddons: result['addons'] as List<AddOnModel>,
          addonSelections: result['addonSelections'] as Map<int, dynamic>,
          context: context,
        );
        _isLoadingNotifier.value = false;
        Navigator.pop(context);
      } else {
        // Handle adding new service with addons
        final transformedAddons = _addonHandler.transformSelectedAddons();
        final inputAddons = transformedAddons.map((addonData) => InputAddon(
          id: addonData['id'] as int,
          serviceId: widget.service?.id ?? 0,
          selectedTypeId: addonData['selected_type_id'] as int?,
          count: addonData['count'] as int?,
          selectedQuestionOptionId: addonData['selected_question_option_id'] as int?,
        )).toList();

        await ref.read(cartNotifierProvider.notifier).addToCart(
          service: widget.service!,
          context: context,
          optionId: widget.optionId,
          packageId: widget.packageId,
          packageBookingId: widget.packageBookingId,
          isPackageServiceBooking: widget.isPackageServiceBooking,
          preSelectedAddons: inputAddons,
          isFromAddonScreen: true,
        );
        
        _isLoadingNotifier.value = false;
        
        // Don't call Navigator.pop() here - let CartNotifier handle navigation
      }
    } catch (e) {
      debugPrint('Error handling button action: $e');
      _isLoadingNotifier.value = false;
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
      
      if (widget.isYourTaskList) {
        Navigator.pop(context);
      }
    }
  }
}
