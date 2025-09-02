import 'package:bookmytask/core/extensions/string.dart';
import 'package:bookmytask/feature/cart/addons/provider/addon_provider.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:bookmytask/feature/task/providers/fetch_addons_provider.dart';
import 'package:bookmytask/feature/task/screens/cart_screen.dart';
import 'package:bookmytask/feature/task/widgets/add_task.dart';
import 'package:bookmytask/feature/task/widgets/add_task_web.dart';
import 'package:bookmytask/feature/cart/widgets/category_conflict_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:flutter/foundation.dart';
import '../../cart/addons/addon_screen.dart';
import '../models/service_model.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';

class DynamicQuestionnaireWidget extends ConsumerStatefulWidget {
  DynamicQuestionnaireWidget({
    required this.serviceId,
    required this.serviceName,
    required this.categoryId,
    required this.service,
    this.packageId,
    this.packageBookingId,
    super.key,
  });
  final int serviceId;
  final String serviceName;
  final ServiceModel service;
  final int categoryId;
  final int? packageId;
  final int? packageBookingId;

  @override
  ConsumerState<DynamicQuestionnaireWidget> createState() =>
      _DynamicQuestionnaireWidgetState();
}

class _DynamicQuestionnaireWidgetState
    extends ConsumerState<DynamicQuestionnaireWidget> {
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeQuestionnaire();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _isLoadingNotifier.dispose();
    super.dispose();
  }

  Future<void> _initializeQuestionnaire() async {
    try {
      await ref.read(initialQuestionProvider(widget.serviceId).future);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _handleBack() {
    final currentIndex = ref.read(currentQuestionIndexProvider);
    if (currentIndex > 0) {
      ref.read(currentQuestionIndexProvider.notifier).state = currentIndex - 1;

      // Scroll to top when going back
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  // Check for category conflict and handle it
  Future<bool> _handleCategoryConflict(int categoryId) async {
    final cartNotifier = ref.read(cartProvider.notifier);
    
    if (cartNotifier.hasDifferentCategory(categoryId)) {
      final currentCategoryName = cartNotifier.getCartCategoryName();
      final newCategoryName = cartNotifier.getCategoryNameById(categoryId);
      
      final shouldReplace = await CategoryConflictDialog.show(
        context,
        currentCategoryName: currentCategoryName ?? 'Unknown Category',
        newCategoryName: newCategoryName ?? 'Unknown Category',
      ) ?? false;
      
      if (shouldReplace) {
        // User chose to replace, clear cart
        cartNotifier.clearCart();
        return true;
      } else {
        // User cancelled
        return false;
      }
    }
    
    // No conflict
    return true;
  }

  void _handleBooking() async {
    if (!mounted) return;
    _isLoadingNotifier.value = true;

    try {
      final selectedOptions = ref.read(selectedOptionsProvider);
      final history = ref.read(questionHistoryProvider);
      final currentIndex = ref.read(currentQuestionIndexProvider);

      if (history.isNotEmpty && currentIndex < history.length) {
        final currentQuestion = history[currentIndex];
        final selectedOption = selectedOptions[currentQuestion.id];

        if (selectedOption != null) {
          print('Selected option ID: ${selectedOption.optionId}');

          // Check if service has addons first
          final hasAddons = !(await ref.read(taskServiceProvider).shouldSkipAddOnsStep(widget.service));
          print('Has addons: $hasAddons');
          print('Service addons check response: ${await ref.read(addOnsProvider(widget.service.id ?? 0).future)}');

          // Reset loading state before proceeding
          _isLoadingNotifier.value = false;

          // Handle normal services (non-package)
          if (widget.service.type != "PACKAGE") {
            print('Handling normal service booking');
            
            if (hasAddons) {
              print('Service has addons, showing addon sheet');
              // Close questionnaire first
              if (!mounted) return;
              Navigator.pop(context);
              
              // Show AddTaskModelSheet for addons
              if (kIsWeb) {
                showDialog(
                  context: context,
                  builder: (context) => CommonWebModalSheet(
                    child: IntrinsicWidth(
                      child: IntrinsicHeight(
                        child: AddonScreenModelSheet(
                          service: widget.service,
                          isYourTaskList: false,
                          categoryId: widget.categoryId,
                          packageId: widget.packageId,
                          packageBookingId: widget.packageBookingId,
                          isPackageServiceBooking: widget.packageBookingId != null,
                          optionId: selectedOption.optionId,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddonScreenModelSheet(
                    service: widget.service,
                    isYourTaskList: false,
                    categoryId: widget.categoryId,
                    packageId: widget.packageId,
                    packageBookingId: widget.packageBookingId,
                    isPackageServiceBooking: widget.packageBookingId != null,
                    optionId: selectedOption.optionId,
                  ),
                );
              }
            } else {
              print('Service has no addons, going to cart');
              
              // Check for category conflict first
              final canProceed = await _handleCategoryConflict(widget.categoryId);
              if (!canProceed) {
                return; // User cancelled
              }
              
              // No addons, add to cart and go to cart
              final cartItem = CartItem(
                service: widget.service,
                questionOptionId: selectedOption.optionId,
                addons: [], // No addons
                addonSelections: {}, // No addon selections
                packageId: widget.service.type == "PACKAGE" ? (widget.packageId ?? widget.service.id) : null,
                packageBookingId: widget.packageBookingId,
                isPackageServiceBooking: widget.packageBookingId != null,
                categoryId: widget.categoryId,
              );

              // Add to cart
              ref.read(cartProvider.notifier).addToCart(cartItem);

              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(),
                ),
              );
            }
          }
          // Handle linked service packages
          else if (widget.service.packageSubtype == "LINKED_TO_SERVICE") {
            if (hasAddons) {
              // Show AddTaskModelSheet first
              if (kIsWeb) {
                showDialog(
                  context: context,
                  builder: (context) => CommonWebModalSheet(
                    child: IntrinsicWidth(
                      child: IntrinsicHeight(
                        child: AddonScreenModelSheet(
                          service: widget.service,
                          isYourTaskList: false,
                          categoryId: widget.categoryId,
                          packageId: widget.packageId ?? widget.service.id,
                          packageBookingId: widget.packageBookingId,
                          isPackageServiceBooking: widget.packageBookingId != null,
                          optionId: selectedOption.optionId,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddonScreenModelSheet(
                    service: widget.service,
                    isYourTaskList: false,
                    categoryId: widget.categoryId,
                    packageId: widget.packageId ?? widget.service.id,
                    packageBookingId: widget.packageBookingId,
                    isPackageServiceBooking: widget.packageBookingId != null,
                    optionId: selectedOption.optionId,
                  ),
                );
              }
              // Now close the questionnaire
              if (mounted) {
                Navigator.pop(context);
              }
            } else {
              // Check for category conflict first
              final canProceed = await _handleCategoryConflict(widget.categoryId);
              if (!canProceed) {
                return; // User cancelled
              }
              
              // No addons, go directly to cart
              await ref.read(taskServiceProvider).updatePriceBreakdown(
                serviceId: widget.service.id.toString(),
                optionId: selectedOption.optionId,
                isFromPackage: widget.packageBookingId == null,
                packageId: widget.packageId ?? widget.service.id,
                isPackageServiceBooking: widget.packageBookingId != null,
              );

              if (!mounted) return;
              
              // Close questionnaire and navigate to cart
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(),
                ),
              );
            }
          }
          // Handle other package types
          else {
            if (!mounted) return;
            Navigator.pop(context);

            if (hasAddons) {
              // Show AddTaskModelSheet
              if (kIsWeb) {
                showDialog(
                  context: context,
                  builder: (context) => CommonWebModalSheet(
                    child: IntrinsicWidth(
                      child: IntrinsicHeight(
                        child: AddonScreenModelSheet(
                          service: widget.service,
                          isYourTaskList: false,
                          categoryId: widget.categoryId,
                          packageId: widget.packageId,
                          packageBookingId: widget.packageBookingId,
                          isPackageServiceBooking: widget.packageBookingId != null,
                          optionId: selectedOption.optionId,
                        ),
                      ),
                    ),
                  ),
                );
              } else {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => AddonScreenModelSheet(
                    service: widget.service,
                    isYourTaskList: false,
                    categoryId: widget.categoryId,
                    packageId: widget.packageId,
                    packageBookingId: widget.packageBookingId,
                    isPackageServiceBooking: widget.packageBookingId != null,
                    optionId: selectedOption.optionId,
                  ),
                );
              }
            } else {
              // Check for category conflict first
              final canProceed = await _handleCategoryConflict(widget.categoryId);
              if (!canProceed) {
                return; // User cancelled
              }
              
              // No addons, add to cart and go to cart
              final cartItem = CartItem(
                service: widget.service,
                questionOptionId: selectedOption.optionId,
                addons: [], // No addons
                addonSelections: {}, // No addon selections
                packageId: widget.service.type == "PACKAGE" ? widget.packageId : null,
                packageBookingId: widget.packageBookingId,
                isPackageServiceBooking: widget.packageBookingId != null,
                categoryId: widget.categoryId,
              );

              // Add to cart
              ref.read(cartProvider.notifier).addToCart(cartItem);

              if (!mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => CartPage(),
                ),
              );
            }
          }
        }
      }
    } catch (e) {
      print("Error in _handleBooking: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(questionHistoryProvider);
    final currentIndex = ref.watch(currentQuestionIndexProvider);
    final isCompleteAsync = ref.watch(isQuestionnaireCompleteProvider);
    final totalPrice = ref.watch(totalPriceProvider);

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                verticalSpaceSmall,
                Text(
                  widget.serviceName.toTitleCase(),
                  style: appTextTheme.titleMedium
                      ?.copyWith(color: AppColors.secondary, fontSize: 22),
                ),
                verticalSpaceMoreThanRegular,
                if (history.isNotEmpty) ...[
                  Container(
                    width: kIsWeb ? MediaQuery.of(context).size.width * 0.3 : null,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xffF2F2F2),
                    ),
                    child: _buildQuestionContent(history[currentIndex]),
                  ),
                  verticalSpaceMoreThanRegular,
                  Center(
                      child: _buildProgressIndicator(
                          history.length, currentIndex)),
                ] else
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
          verticalSpaceRegular,
          isCompleteAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (isComplete) => isComplete
                ? _buildSummaryFooter(totalPrice, history[currentIndex])
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionContent(QuestionModel question) {
    final optionsAsync = ref.watch(questionOptionsProvider(
        (question.id ?? -999, widget.service.type == "PACKAGE")));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.title ?? '-',
            style: appTextTheme.titleMedium?.copyWith(fontSize: 22)),
        if ((question.description ?? '').isNotEmpty) ...[
          verticalSpaceSmall,
          Text(
            question.description ?? '-',
            style:
                appTextTheme.bodyMedium?.copyWith(color: AppColors.secondary),
          ),
        ],
        if ((question.notes ?? '').isNotEmpty) ...[
          verticalSpaceSmall,
          Text(
            question.notes ?? '-',
            style:
                appTextTheme.bodySmall?.copyWith(color: AppColors.greyColor2),
          ),
        ],
        verticalSpaceRegular,
        optionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) => Center(
            child: Column(
              children: [
                Text(
                  'Error loading options: ${error.toString()}',
                  style: const TextStyle(color: Colors.red),
                ),
                ElevatedButton(
                  onPressed: () =>
                      ref.refresh(questionOptionsProvider((question.id ?? -999,widget.service.type=="SERVICE"))),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
          data: (options) => Column(
            children: options
                .map(
                    (option) => _buildOptionWidget(option, question.id ?? -999))
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSelectionOption(
      OptionModel option, int questionId, bool isSelected) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _handleOptionSelection(option, questionId),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: isSelected ? AppColors.secondary : Colors.white,
              border: Border.all(color: const Color(0xffCACACA)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        option.title ?? '-',
                        style: appTextTheme.titleSmall?.copyWith(
                            color:
                                isSelected ? Colors.white : AppColors.primary,
                            fontSize: 14),
                      ),
                      if ((option.description ?? '').isNotEmpty) ...[
                        verticalSpaceSmall,
                        Text(
                          option.description ?? '-',
                          style: appTextTheme.bodySmall?.copyWith(
                            color: isSelected
                                ? Colors.white.withOpacity(.6)
                                : AppColors.secondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (option.price != null) ...[
                  RichText(
                    text: TextSpan(
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.white),
                      children: [
                        if (option.discountType != null) ...[
                          TextSpan(
                            text: '₹${option.price}',
                            style: TextStyle(
                                decoration: TextDecoration.lineThrough,
                                color: isSelected
                                    ? Colors.white.withOpacity(0.6)
                                    : AppColors.greyColor2,
                                fontSize: 12),
                          ),
                          const TextSpan(text: '  '),
                          TextSpan(
                              text: '₹${option.finalPrice?.toStringAsFixed(2)}',
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontSize: 12)),
                        ] else
                          TextSpan(
                              text: '₹${option.price}',
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOptionWidget(OptionModel option, int questionId) {
    final selectedOptions = ref.watch(selectedOptionsProvider);
    final isSelected = selectedOptions[questionId]?.optionId == option.id;

    switch (option.optionType) {
      case OptionType.COUNTER:
        return _buildCounterOption(option, questionId, isSelected);
      case OptionType.REDIRECT:
        return _buildRedirectOption(option, questionId, isSelected);
      case OptionType.ZERO_PRICED:
        return _buildZeroPricedOption(option, questionId, isSelected);
      case OptionType.SELECTION:
      default:
        return _buildSelectionOption(option, questionId, isSelected);
    }
  }

  Widget _buildCounterOption(
      OptionModel option, int questionId, bool isSelected) {
    final selectedOptions = ref.watch(selectedOptionsProvider);
    final currentCount =
        selectedOptions[questionId]?.quantity ?? option.minUnit ?? 0;

    return InkWell(
      onTap: () => _handleOptionSelection(option, questionId),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
          border: Border.all(
              color: isSelected ? AppColors.primary : const Color(0xffCACACA)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  option.title ?? '-',
                  style: appTextTheme.titleSmall?.copyWith(
                    fontSize: 14,
                    color: AppColors.primary,
                  ),
                ),
                if (option.perUnitPrice != null)
                  Text(
                    '₹${option.perUnitPrice! * currentCount}',
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.primary, fontSize: 12),
                  ),
              ],
            ),
            if ((option.description ?? '').isNotEmpty) ...[
              verticalSpaceSmall,
              Text(
                option.description ?? '-',
                style: appTextTheme.bodySmall?.copyWith(
                  color: AppColors.secondary,
                ),
              ),
            ],
            verticalSpaceSmall,
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: currentCount > (option.minUnit ?? 0)
                      ? () =>
                          _updateCounter(option, questionId, currentCount - 1)
                      : null,
                  child: Icon(Icons.remove,
                      color: currentCount > (option.minUnit ?? 0)
                          ? AppColors.secondary
                          : Colors.grey[400]),
                ),
                horizontalSpaceSmall,
                Text(
                  currentCount.toString(),
                  style: appTextTheme.titleSmall?.copyWith(fontSize: 14),
                ),
                horizontalSpaceSmall,
                InkWell(
                  onTap: () =>
                      _updateCounter(option, questionId, currentCount + 1),
                  child: const Icon(Icons.add, color: AppColors.secondary),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

/*  Widget _buildRedirectOption(OptionModel option, int questionId, bool isSelected) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.grey[600],
        border: Border.all(color: const Color(0xffCACACA)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.title ?? '-',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if ((option.description ?? '').isNotEmpty) ...[
                  verticalSpaceSmall,
                  Text(
                    option.description ?? '-',
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.white70,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            onPressed: () => _handleRedirect(option),
            icon: const Icon(Icons.arrow_forward_ios, color: Colors.white),
          ),
        ],
      ),
    );
  }*/

  Widget _buildRedirectOption(
      OptionModel option, int questionId, bool isSelected) {
    if (option.linkedServiceId == null) {
      return const SizedBox.shrink();
    }

    final linkedServiceAsync =
        ref.watch(linkedServiceProvider(option.linkedServiceId!));

    return linkedServiceAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => Center(
        child: Text('Error: ${error.toString()}'),
      ),
      data: (linkedService) => InkWell(
        onTap: () => _handleOptionSelection(option, questionId),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: isSelected ? Colors.grey[600] : Colors.white,
            border: Border.all(color: const Color(0xffCACACA)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                option.title ?? '-',
                style: appTextTheme.titleSmall?.copyWith(
                  fontSize: 14,
                  color: isSelected ? Colors.white : AppColors.primary,
                ),
              ),
              if (isSelected) ...[
                verticalSpaceSmall,
                Text(
                  option.note ?? '-',
                  style: appTextTheme.headlineSmall?.copyWith(
                    fontSize: 12,
                    color: AppColors.greyColor3,
                  ),
                ),
                if (linkedService.price != null) ...[
                  verticalSpaceSmall,
                  RichText(
                    text: TextSpan(
                      style: appTextTheme.titleSmall
                          ?.copyWith(color: Colors.white),
                      children: [
                        if (linkedService.discountValue != null &&
                            linkedService.discountValue! > 0) ...[
                          TextSpan(
                            text: '₹${linkedService.price}',
                            style: TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: Colors.white.withOpacity(0.6),
                            ),
                          ),
                          const TextSpan(text: ' '),
                          TextSpan(
                            text:
                                '₹${linkedService.finalPrice?.toStringAsFixed(2)}',
                          ),
                        ] else
                          TextSpan(text: '₹${linkedService.price}'),
                      ],
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZeroPricedOption(
      OptionModel option, int questionId, bool isSelected) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
        border: Border.all(color: const Color(0xffCACACA)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  option.title ?? '-',
                  style: appTextTheme.titleSmall?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                verticalSpaceSmall,
                Text(
                  'Our representative will contact you on booking',
                  style: appTextTheme.bodySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '₹150',
            style: appTextTheme.titleSmall?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  void _handleOptionSelection(OptionModel option, int questionId) async {
    try {
      final selectedOptions = ref.read(selectedOptionsProvider);

      final selectionData = OptionSelectionData(
        optionId: option.id ?? -999,
        price: option.price,
        type: option.optionType ?? OptionType.SELECTION,
      );

      ref.read(selectedOptionsProvider.notifier).state = {
        ...selectedOptions,
        questionId: selectionData,
      };

      // For REDIRECT type, handle navigation
      if (option.optionType == OptionType.REDIRECT &&
          option.linkedServiceId != null) {
        // Navigator.pop(context);
        // TODO: Navigate to linked service
        return;
      }

      // For other types, check for next questions
      final nextQuestionsResult = await ref.read(
        nextQuestionsProvider((
          serviceId: widget.serviceId,
          parentQuestionId: questionId,
          parentOptionId: option.id ?? -999,
          optionType: option.optionType,
        )).future,
      );

      if (nextQuestionsResult.isNotEmpty) {
        final history = ref.read(questionHistoryProvider);
        final currentIndex = ref.read(currentQuestionIndexProvider);

        final newHistory = history.sublist(0, currentIndex + 1);
        newHistory.add(nextQuestionsResult.first);

        ref.read(questionHistoryProvider.notifier).state = newHistory;
        ref.read(currentQuestionIndexProvider.notifier).state =
            currentIndex + 1;

        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  void _updateCounter(OptionModel option, int questionId, int newCount) async {
    final selectedOptions = ref.read(selectedOptionsProvider);
    final totalPrice = (option.perUnitPrice ?? 0) * newCount;

    final selectionData = OptionSelectionData(
      optionId: option.id ?? -999,
      price: totalPrice,
      quantity: newCount,
      type: OptionType.COUNTER,
    );

    ref.read(selectedOptionsProvider.notifier).state = {
      ...selectedOptions,
      questionId: selectionData,
    };

    // Check for next questions only on first selection
    if (!selectedOptions.containsKey(questionId)) {
      final nextQuestionsResult = await ref.read(
        nextQuestionsProvider((
          serviceId: widget.serviceId,
          parentQuestionId: questionId,
          parentOptionId: option.id ?? -999,
          optionType: OptionType.COUNTER,
        )).future,
      );

      if (nextQuestionsResult.isNotEmpty) {
        final history = ref.read(questionHistoryProvider);
        final currentIndex = ref.read(currentQuestionIndexProvider);

        final newHistory = history.sublist(0, currentIndex + 1);
        newHistory.add(nextQuestionsResult.first);

        ref.read(questionHistoryProvider.notifier).state = newHistory;
        ref.read(currentQuestionIndexProvider.notifier).state =
            currentIndex + 1;

        _scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    }
  }

  Widget _buildProgressIndicator(int totalSteps, int currentStep) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (currentStep > 0)
          InkWell(
            onTap: _handleBack,
            child: const Icon(Icons.keyboard_arrow_left, color: Colors.black54),
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(totalSteps, (index) {
              bool isActive = index <= currentStep;
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.radio_button_checked,
                    size: 16,
                    color: isActive ? Colors.orange : const Color(0xffEBEBEB),
                  ),
                  if (index != totalSteps - 1)
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: 40,
                      height: 2,
                      color: const Color(0xffD9D9D9),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryFooter(num totalPrice, QuestionModel question) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _handleBooking(),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
        child: Text(
          'Add Task',
          style: appTextTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontSize: kIsWeb ? 24 : 18,
              fontWeight: kIsWeb
                  ? FontWeight.w400
                  : FontWeight.w500),
        ),
      ),
    );
  }
}
