import 'package:bookmytask/core/theme/app_colors.dart';
import 'package:bookmytask/core/theme/text_theme.dart';
import 'package:bookmytask/core/utility/design_utility.dart';
import 'package:bookmytask/feature/task/models/coupon_model.dart';
import 'package:bookmytask/feature/task/providers/coupon_provider.dart';
import 'package:bookmytask/feature/task/providers/cart_provider.dart';
import 'package:bookmytask/feature/task/service/task_service.dart';
import 'package:bookmytask/feature/task/widgets/coupon_details_modal_sheet_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
  final FocusNode _focusNode = FocusNode();
  
  String? _selectedCouponCode;

  @override
  void initState() {
    super.initState();
    // Check if there's already an applied coupon
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isNotEmpty && cartItems.first.couponCode != null) {
        setState(() {
          _selectedCouponCode = cartItems.first.couponCode;
          _couponController.text = cartItems.first.couponCode!;
        });
      }
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    _isLoadingNotifier.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  // Method to check if entered coupon code is valid
  bool _isValidCoupon(String code, List<CouponModel> coupons) {
    return coupons.any((coupon) => coupon.code.toLowerCase() == code.toLowerCase());
  }

  // Method to apply coupon and update pricing
  Future<void> _applyCoupon() async {
    if (_selectedCouponCode == null) return;
    
    _isLoadingNotifier.value = true;
    
    try {
      final cartItems = ref.read(cartProvider);
      if (cartItems.isNotEmpty) {
        final categoryId = cartItems.first.categoryId;
        
        // Update coupon in cart
        ref.read(cartProvider.notifier).updateCouponForCategory(categoryId, _selectedCouponCode);
        
        // Update pricing breakdown with coupon code
        await ref.read(taskServiceProvider).updateMultiServicePriceBreakdown(
          categoryId: categoryId,
          couponCode: _selectedCouponCode,
        );
        
        // Coupon applied successfully
        
        // Close the modal
        if (mounted) {
          Navigator.pop(context, _selectedCouponCode);
        }
      }
    } catch (e) {
      // Handle error
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to apply coupon: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      _isLoadingNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final couponsAsync = ref.watch(couponsProvider);
    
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
              controller: widget.scrollController,
              child: Padding(
                padding: kIsWeb
                    ? const EdgeInsets.all(24.0)
                    : const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Text(
                      "Apply coupons & offers",
                      style: appTextTheme.titleMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                    verticalSpaceMedium,
                    // Coupon input field
                    TextField(
                      controller: _couponController,
                      focusNode: _focusNode,
                      onChanged: (value) {
                        // Update selected coupon when typing
                        couponsAsync.whenData((couponResponse) {
                          final coupons = couponResponse.coupons;
                          final enteredCode = value.trim();
                          if (_isValidCoupon(enteredCode, coupons)) {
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
                        hintStyle: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                        ),
                        filled: true,
                        fillColor: Colors.grey[50],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[300]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 2,
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      textCapitalization: TextCapitalization.characters,
                    ),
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
                    couponsAsync.when(
                      data: (couponResponse) {
                        final coupons = couponResponse.coupons;
                        if (coupons.isEmpty) {
                          return Container(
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
                          );
                        }
                        return Column(
                          children: coupons.asMap().entries.map((entry) {
                            final index = entry.key;
                            final coupon = entry.value;
                            return Column(
                              children: [
                                _buildCouponTile(coupon),
                                if (index < coupons.length - 1) // Add divider except for last item
                                  const Divider(
                                    height: 1,
                                    thickness: 1,
                                    color: Color(0xFFE0E0E0),
                                  ),
                              ],
                            );
                          }).toList(),
                        );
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
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Apply button
          Padding(
            padding: kIsWeb ? const EdgeInsets.all(24.0) : const EdgeInsets.all(16.0),
            child: SizedBox(
              width: double.infinity,
              child: ValueListenableBuilder<bool>(
                valueListenable: _isLoadingNotifier,
                builder: (context, isLoading, _) {
                  final hasSelectedCoupon = _selectedCouponCode != null && _selectedCouponCode!.isNotEmpty;
                  
                  return ElevatedButton(
                    onPressed: isLoading || !hasSelectedCoupon
                        ? null
                        : _applyCoupon,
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
                            "Apply",
                            style: appTextTheme.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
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

  Widget _buildCouponTile(CouponModel coupon) {
    final isSelected = _selectedCouponCode == coupon.code;
    
    return InkWell(
      onTap: () {
        setState(() {
          _selectedCouponCode = coupon.code;
          _couponController.text = coupon.code;
        });
      },
      child: Container(
        color:isSelected ?AppColors.primary.withOpacity(.08) : Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 8),
        child: Row(
          children: [
            // Amazon Pay logo placeholder
            const Icon(Icons.discount,color: AppColors.primary,),
        horizontalSpaceSmall,
        Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    coupon.code,
                    style: appTextTheme.titleSmall?.copyWith(
                      color: AppColors.primary,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    coupon.name,
                    style: appTextTheme.titleSmall?.copyWith(
                      color: Colors.black,
                      fontSize: 14,
                    ),
                  ),
                  verticalSpaceTiny,
                  Text(
                    coupon.shortDescription,
                    style: appTextTheme.headlineSmall?.copyWith(
                      color:  Colors.black,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpaceSmall,
              InkWell(
                onTap: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => CouponDetailsModalSheet(coupon: coupon),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xfff2f2f2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    "View details",
                    style: appTextTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}