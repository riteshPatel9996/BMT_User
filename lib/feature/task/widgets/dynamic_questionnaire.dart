import 'package:bookmytask/core/extensions/string.dart';
import 'package:bookmytask/feature/cart/model/add_cart_item_model.dart';
import 'package:bookmytask/feature/cart/providers/cart_notifier.dart';
import 'package:bookmytask/feature/task/models/option.dart';
import 'package:bookmytask/feature/task/models/question.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/providers/questionnaire_provider.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../models/service_model.dart';

class DynamicQuestionnaireWidget extends ConsumerStatefulWidget {
  DynamicQuestionnaireWidget({
    required this.serviceId,
    required this.serviceName,
    required this.service,
    this.packageId,
    this.packageBookingId,
    this.addonsFromHome,
    this.isFromHome = false,
    super.key,
  });
  final int serviceId;
  final String serviceName;
  final ServiceModel service;
  final int? packageId;
  final int? packageBookingId;
  final List<InputAddon>? addonsFromHome;
  final bool isFromHome;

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
          _isLoadingNotifier.value = false;
          if (widget.service.type != "PACKAGE") {
            await _handleNormalService(selectedOption.optionId);
          } else if (widget.service.packageSubtype == "LINKED_TO_SERVICE") {
            await _handleLinkedServicePackage(selectedOption.optionId);
          } else {
            await _handleOtherPackage(selectedOption.optionId);
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Booking failed: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _handleNormalService(int optionId) async {
    try {
      _isLoadingNotifier.value = true;
      
      await ref.read(cartNotifierProvider.notifier).addToCart(
        service: widget.service,
        context: context,
        optionId: optionId,
        packageId: null, // Normal service, no package
        packageBookingId: null,
        isPackageServiceBooking: false,
        isFromQuestionnaire: true,
        preSelectedAddons: widget.addonsFromHome,
        isFromHome: widget.isFromHome, // Use the isFromHome flag passed to widget
      );
      // Navigation is handled by the service provider
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  Future<void> _handleLinkedServicePackage(int optionId) async {
    try {
      _isLoadingNotifier.value = true;
      // Use the flow service to handle linked service package
      await ref.read(cartNotifierProvider.notifier).addToCart(
        service: widget.service,
        context: context,
        optionId: optionId,
        packageId: widget.packageId ?? widget.service.id,
        packageBookingId: widget.packageBookingId,
        isPackageServiceBooking: widget.packageBookingId != null,
        isFromQuestionnaire: true,
        preSelectedAddons: widget.addonsFromHome,
        isFromHome: widget.isFromHome, // Use the isFromHome flag passed to widget
      );
      
      // Navigation is handled by the service provider
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  /// Handle other package types case
  Future<void> _handleOtherPackage(int optionId) async {
    try {
      _isLoadingNotifier.value = true;
      
      // Use the flow service to handle other package types
      await ref.read(cartNotifierProvider.notifier).addToCart(
        service: widget.service,
        context: context,
        optionId: optionId,
        packageId: widget.packageId,
        packageBookingId: widget.packageBookingId,
        isPackageServiceBooking: widget.packageBookingId != null,
        isFromQuestionnaire: true,
        preSelectedAddons: widget.addonsFromHome,
        isFromHome: widget.isFromHome, // Use the isFromHome flag passed to widget
      );
      
      // Navigation is handled by the service provider
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(questionHistoryProvider);
    final currentIndex = ref.watch(currentQuestionIndexProvider);
    final isCompleteAsync = ref.watch(isQuestionnaireCompleteProvider);
    final totalPrice = ref.watch(totalPriceProvider);

    return Column(
      children: [
        SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              verticalSpaceSmall,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.serviceName.toTitleCase(),
                    style: appTextTheme.titleMedium
                        ?.copyWith(color: AppColors.secondary, fontSize: kIsWeb ? 22 : 22.sp),
                  ),
                  kIsWeb ? const SizedBox.shrink() : InkWell(
                    onTap: () {
                      Navigator.pop(context);
                    },
                    child: const Icon(
                      Icons.cancel,
                      color: AppColors.secondary,
                      size: 30,
                    ),
                  ),
                ],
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
    );
  }

  Widget _buildQuestionContent(QuestionModel question) {
    final isLinkedServicePackage = widget.service.type == "PACKAGE" && 
                                   widget.service.packageSubtype == "LINKED_TO_SERVICE";
    final serviceTypeForQuestionnaire = isLinkedServicePackage ? "SERVICE" : widget.service.type;
    
    final isPackage = widget.service.type == "PACKAGE";
    
    final optionsAsync = ref.watch(questionOptionsProvider(
        (question.id ?? -999, isPackage)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(question.title ?? '-',
            style: appTextTheme.titleMedium?.copyWith(fontSize: kIsWeb ? 22 : 22.sp)),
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
                      ref.refresh(questionOptionsProvider((question.id ?? -999, serviceTypeForQuestionnaire == "PACKAGE"))),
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
                            fontSize: kIsWeb ? 14 : 14.sp),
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
                                fontSize: kIsWeb ? 12 : 12.sp),
                          ),
                          const TextSpan(text: '  '),
                          TextSpan(
                              text: '₹${option.finalPrice?.toStringAsFixed(2)}',
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontSize: kIsWeb ? 12 : 12.sp)),
                        ] else
                          TextSpan(
                              text: '₹${option.price}',
                              style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : AppColors.primary,
                                  fontSize: kIsWeb ? 12 : 12.sp)),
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
                    fontSize: kIsWeb ? 14 : 14.sp,
                    color: AppColors.primary,
                  ),
                ),
                if (option.perUnitPrice != null)
                  Text(
                    '₹${option.perUnitPrice! * currentCount}',
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.primary, fontSize: kIsWeb ? 12 : 12.sp),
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
                  style: appTextTheme.titleSmall?.copyWith(fontSize: kIsWeb ? 14 : 14.sp),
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
                  fontSize: kIsWeb ? 14 : 14.sp,
                  color: isSelected ? Colors.white : AppColors.primary,
                ),
              ),
              if (isSelected) ...[
                verticalSpaceSmall,
                Text(
                  option.note ?? '-',
                  style: appTextTheme.headlineSmall?.copyWith(
                    fontSize: kIsWeb ? 12 : 12.sp,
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
    return ValueListenableBuilder<bool>(
      valueListenable: _isLoadingNotifier,
      builder: (context, isLoading, child) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading ? null : () => _handleBooking(),
            style: ElevatedButton.styleFrom(
              backgroundColor: isLoading ? Colors.grey : AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: isLoading
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                : Text(
                    'Add Task',
                    style: appTextTheme.bodyMedium?.copyWith(
                        color: Colors.white,
                        fontSize: kIsWeb ? 24 : 18.sp,
                        fontWeight: kIsWeb
                            ? FontWeight.w400
                            : FontWeight.w500),
                  ),
          ),
        );
      },
    );
  }
}
