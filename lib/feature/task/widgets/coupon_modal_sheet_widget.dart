import 'package:bookmytask/core/constants/paths.dart';
import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/core/widgets/common_model_sheet.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:bookmytask/feature/task/providers/coupon_provider.dart';
import 'package:bookmytask/feature/task/providers/cart_provider.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/coupon_details_modal_sheet_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';

class CouponModalSheet extends StatefulWidget {
  const CouponModalSheet({super.key});

  @override
  State<CouponModalSheet> createState() => _CouponModalSheetState();
}

class _CouponModalSheetState extends State<CouponModalSheet> {
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.delayed(const Duration(milliseconds: 200), () {
        if (mounted) {
          final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    if ((keyboardHeight > 0) != _isKeyboardVisible) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _isKeyboardVisible = keyboardHeight > 0;
          });
        }
      });
    }

    final initialSize = _isKeyboardVisible ? 0.75 : 0.6;

    if (kIsWeb) {
      return CouponContent(scrollController: ScrollController());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: DraggableScrollableSheet(
        initialChildSize: initialSize,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        snapSizes: const [0.5, 0.75, 0.94],
        snap: true,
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
                      color: AppColors.thirdColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
              ),
              CouponContent(
                scrollController: scrollController,
                isKeyboardVisible: _isKeyboardVisible,
              ),
            ],
          );
        },
      ),
    );
  }
}

class CouponContent extends ConsumerStatefulWidget {
  const CouponContent({
    required this.scrollController,
    this.isKeyboardVisible = false,
    super.key,
  });

  final ScrollController scrollController;
  final bool isKeyboardVisible;

  @override
  ConsumerState<CouponContent> createState() => _CouponContentState();
}

class _CouponContentState extends ConsumerState<CouponContent> {
  final TextEditingController _couponController = TextEditingController();
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<bool> _isListLoadingNotifier = ValueNotifier<bool>(false);
  final FocusNode _focusNode = FocusNode();
  final Set<String> _expandedCoupons = <String>{};

  String? _selectedCouponCode;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Check if there's already an applied coupon
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isNotEmpty && cartItems.first.couponCode != null) {
        setState(() {
          _couponController.text = cartItems.first.couponCode!;
        });
      }
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    _isLoadingNotifier.dispose();
    _isListLoadingNotifier.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Method to check if entered coupon code is valid
  bool _isValidCoupon(String code, List<CouponModel> coupons) {
    return coupons
        .any((coupon) => coupon.code.toLowerCase() == code.toLowerCase());
  }

  // Method to apply coupon and update pricing
  Future<void> _applyCoupon(
      {bool isFromList = false, required List<CouponModel> coupons}) async {
    final enteredCode = _couponController.text.trim();

    // Validate coupon code
    if (enteredCode.isEmpty) {
      setState(() {
        _errorMessage = "Please enter a coupon code";
      });
      return;
    }

    // Check if coupon is valid

    if (!_isValidCoupon(enteredCode, coupons)) {
      setState(() {
        _errorMessage = "Invalid coupon code";
      });
      return;
    }

    if (_errorMessage != null) return;

    // Clear any previous error
    setState(() {
      _errorMessage = null;
    });

    // Set loading state based on source
    if (isFromList) {
      _isListLoadingNotifier.value = true;
    } else {
      _isLoadingNotifier.value = true;
    }

    try {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isNotEmpty) {
        final categoryId = cartItems.first.categoryId;

        // Update coupon in cart
        ref
            .read(cartProvider.notifier)
            .updateCouponForCategory(categoryId, enteredCode);

        // Update pricing breakdown with coupon code
        await ref.read(taskServiceProvider).updateMultiServicePriceBreakdown(
              categoryId: categoryId,
              couponCode: enteredCode,
            );

        // Coupon applied successfully
        setState(() {
          _selectedCouponCode = enteredCode;
        });

        // Close the modal
        if (mounted) {
          Navigator.pop(context, enteredCode);
        }
      }
    } catch (e) {
      // Handle error
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to apply coupon: $e";
        });
      }
    } finally {
      if (isFromList) {
        _isListLoadingNotifier.value = false;
      } else {
        _isLoadingNotifier.value = false;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(couponsProvider);

    return couponsAsync.when(
      data: (couponResponse) {
        final coupons = couponResponse.coupons;
        return Container(
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              color: Colors.white,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.only(
                      left: kIsWeb ? 32 : 16, right: kIsWeb ? 32 : 16, top: 32),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          if (kIsWeb)
                            SvgPicture.asset(
                              SvgPaths.percenetageIcon,
                            ),
                          if (kIsWeb) const SizedBox(width: 8),
                          Text(
                            "Apply coupons & offers",
                            style: appTextTheme.displayMedium?.copyWith(
                              color: AppColors.primary,
                              fontWeight:
                                  kIsWeb ? FontWeight.w400 : FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    controller: widget.scrollController,
                    child: Padding(
                      padding: kIsWeb
                          ? const EdgeInsets.only(left: 32, right: 32, top: 24)
                          : const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Coupon input field with Apply button
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _couponController,
                                  focusNode: _focusNode,
                                  onChanged: (value) {
                                    // Clear error message when user starts typing
                                    setState(() {
                                      _errorMessage = null;
                                    });

                                    // Update selected coupon when typing
                                    couponsAsync.whenData((couponResponse) {
                                      final coupons = couponResponse.coupons;
                                      final enteredCode = value.trim();
                                      if (_isValidCoupon(
                                          enteredCode, coupons)) {
                                        setState(() {
                                          _selectedCouponCode = enteredCode;
                                        });
                                      } else {
                                        setState(() {
                                          _selectedCouponCode = null;
                                        });
                                      }
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: "Enter coupon code",
                                    hintStyle: appTextTheme.bodySmall
                                        ?.copyWith(fontSize: 18),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                          width: 1.2,
                                          color: AppColors.thirdColor),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                          width: 1.2,
                                          color: AppColors.thirdColor),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(8),
                                      borderSide: const BorderSide(
                                        color: AppColors.primary,
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 8,
                                    ),
                                  ),
                                  textCapitalization:
                                      TextCapitalization.characters,
                                ),
                              ),
                              if (kIsWeb) horizontalSpaceMedium,
                              if (kIsWeb)
                                ValueListenableBuilder<bool>(
                                  valueListenable: _isLoadingNotifier,
                                  builder: (context, isLoading, _) {
                                    final hasText = _couponController.text
                                        .trim()
                                        .isNotEmpty;

                                    return GestureDetector(
                                      onTap: isLoading || !hasText
                                          ? null
                                          : () => _applyCoupon(
                                              isFromList: false,
                                              coupons: coupons),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 14, vertical: 14),
                                        decoration: BoxDecoration(
                                            color: AppColors.secondary
                                                .withOpacity(0.1),
                                            borderRadius:
                                                const BorderRadius.all(
                                                    Radius.circular(8))),
                                        child: Text(
                                          "Apply",
                                          style: appTextTheme.bodySmall
                                              ?.copyWith(fontSize: 18),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                            ],
                          ),
                          // Error message display
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: Colors.red[600],
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    _errorMessage!,
                                    style: appTextTheme.bodySmall?.copyWith(
                                      color: Colors.red[600],
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                          verticalSpaceMedium,
                          // Offers for you section
                          Text(
                            "Offers for you",
                            style: appTextTheme.bodyMedium?.copyWith(
                              color: AppColors.primary,
                            ),
                          ),
                          verticalSpaceMedium,
                          // Coupons list

                          if (coupons.isEmpty)
                            Container(
                              padding: const EdgeInsets.all(32),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.local_offer_outlined,
                                    size: 48,
                                    color: Colors.grey[400],
                                  ),
                                  verticalSpaceSmall,
                                  Text(
                                    "No offers available",
                                    style: appTextTheme.bodyMedium?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          Column(
                            children: [
                              Column(
                                children: coupons.asMap().entries.map((entry) {
                                  final index = entry.key;
                                  final coupon = entry.value;
                                  return Column(
                                    children: [
                                      _buildCouponTile(coupon, coupons),
                                      if (index < coupons.length - 1) ...[
                                        verticalSpaceRegular,
                                        const Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: Color(0xFFE0E0E0),
                                        ),
                                        verticalSpaceRegular,
                                      ],
                                    ],
                                  );
                                }).toList(),
                              ),
                              verticalSpaceMediumLarge,
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                ),
                if (!kIsWeb)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: ElevatedButton(
                      onPressed: () =>
                          _applyCoupon(isFromList: false, coupons: coupons),
                      child: Text("Apply", style: appTextTheme.bodyMedium),
                    ),
                  ),
                verticalSpaceSmall,
              ],
            ));
      },
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Colors.grey[400],
            ),
            verticalSpaceSmall,
            Text(
              "Failed to load offers",
              style: appTextTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCouponTile(CouponModel coupon, List<CouponModel> coupons) {
    final isExpanded = _expandedCoupons.contains(coupon.code);
    return Column(
      children: [
        Row(
          children: [
            // Discount icon
            SvgPicture.asset(SvgPaths.pay),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.name,
                    style: appTextTheme.titleSmall
                        ?.copyWith(color: AppColors.blackColor),
                  ),
                  verticalSpaceTiny,
                  Text(
                    coupon.shortDescription,
                    style: appTextTheme.bodySmall
                        ?.copyWith(color: AppColors.blackColor),
                  ),
                  verticalSpaceTiny,
                  if (!isExpanded)
                    InkWell(
                      onTap: () {
                        if (!kIsWeb) {
                          showModalBottomSheet(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) =>
                                CouponDetailsModalSheet(coupon: coupon),
                          );
                        } else {
                          setState(() {
                            if (isExpanded) {
                              _expandedCoupons.remove(coupon.code);
                            } else {
                              _expandedCoupons.add(coupon.code);
                            }
                          });
                        }
                      },
                      child: Text(
                        "View details",
                        style: appTextTheme.bodyMedium?.copyWith(
                            color: AppColors.secondary, fontSize: 12),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // Apply button
            ValueListenableBuilder<bool>(
              valueListenable: _isListLoadingNotifier,
              builder: (context, isLoading, _) {
                return GestureDetector(
                  onTap: isLoading
                      ? null
                      : () {
                          setState(() {
                            _selectedCouponCode = coupon.code;
                            _couponController.text = coupon.code;
                            _errorMessage = null; // Clear any previous error
                          });
                          _selectedCouponCode = coupon.code;
                          _couponController.text = coupon.code;
                          _errorMessage = null;
                          _applyCoupon(isFromList: true, coupons: coupons);
                        },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      color: AppColors.thirdColor.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "Apply",
                      style: appTextTheme.displaySmall?.copyWith(
                        color: AppColors.secondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
        // Expandable details section
        if (isExpanded) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  coupon.shortDescription,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
                verticalSpaceTiny,
                Text(
                  coupon.description,
                  style: appTextTheme.displaySmall?.copyWith(
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
        if (isExpanded)
          Align(
            alignment: Alignment.bottomLeft,
            child: InkWell(
              onTap: () {
                setState(() {
                  if (isExpanded) {
                    _expandedCoupons.remove(coupon.code);
                  } else {
                    _expandedCoupons.add(coupon.code);
                  }
                });
              },
              child: Text(
                "Hide details",
                style: appTextTheme.bodyMedium
                    ?.copyWith(color: AppColors.secondary, fontSize: 12),
              ),
            ),
          ),
      ],
    );
  }
}
